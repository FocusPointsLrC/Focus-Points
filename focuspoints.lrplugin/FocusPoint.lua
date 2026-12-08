--[[
  Original work © Whizzbang Inc
  Ongoing maintenance and modifications © 2026 Karsten Gieselmann

  Licensed under the Apache License, Version 2.0 (the "License");
  you may not use this file except in compliance with the License.
  You may obtain a copy of the License at

     http://www.apache.org/licenses/LICENSE-2.0

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an "AS IS" BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.
--]]

--[[----------------------------------------------------------------------------
  FocusPoint.lua

  Purpose of this module:
  Entry point for 'Show Focus Point' menu command.
  Main control of data processing and user dialog.
------------------------------------------------------------------------------]]
local FocusPoint = {}

-- Imported LR namespaces
local LrApplication         = import  'LrApplication'
local LrApplicationView    -- import only for SDK 7.4 and later
local LrBinding             = import  'LrBinding'
local LrColor               = import  'LrColor'
local LrDate                = import  'LrDate'
local LrDevelopController   = import  'LrDevelopController'
local LrDialogs             = import  'LrDialogs'
local LrFunctionContext     = import  'LrFunctionContext'
local LrHttp                = import  'LrHttp'
local LrPrefs               = import  'LrPrefs'
local LrSelection          -- import only for SDK 6.0 and later
local LrTasks               = import  'LrTasks'
local LrView                = import  'LrView'

-- Required Lua definitions
local Crop                  = require 'Crop'
local ExifUtils             = require 'ExifUtils'
local FocusInfo             = require 'FocusInfo'
local FocusPointDialog      = require 'FocusPointDialog'
local FocusPointPrefs       = require 'FocusPointPrefs'
local GlobalDefs            = require 'GlobalDefs'
local KeyboardLayout        = require 'KeyboardLayout'
local Log                   = require 'Log'
local PointsRendererFactory = require 'PointsRendererFactory'
local Straighten            = require 'Straighten'
local Utf8                  = require 'Utf8'
local Utils                 = require 'Utils'

--[[----------------------------------------------------------------------------
  private void
  showFocusPoint()

  Invoked when 'Focus Point Viewer -> Show Focus Points' is selected.
  Reads the metadata from the selected photo's image file, processes autofocus
  information, and displays a dialog to:
  - visualize focus points
  - display relevant image/shooting/focus information
  - tag (flag, rate or color) the current image
------------------------------------------------------------------------------]]
local function showFocusPoint()

  LrFunctionContext.callWithContext("showFocusPointDialog", function(context)

    local catalog = LrApplication.activeCatalog()
    local current
    local errorMsg
    local photoView, infoView
    local rendererTable
    local metadata
    local switchedToLibrary
    local userResponse
    local exitPlugin
    local startTimer, stopTimer
    local exitDialog        -- per-iteration flag: end wait loop / close floating dialog
    local pendingNewPhoto   -- target photo set from selectionChangeObserver (auto-refresh on photo change in Library)
    local dialogIteration = 0  -- generation counter to ignore stale callbacks from previous iterations
    local floatingDialogClose  -- function to programmatically close the current floating dialog (set by onShow)
    local clicked = false
    local straightenBusy = false
    local undoCrops = {}
    local undoTransforms = {}
    local prefs = LrPrefs.prefsForPlugin( nil )

    local originalCropSignature, originalTransformSignature

    local function getCropSignature(photo)
      local settings = photo:getDevelopSettings()
      return table.concat({
        settings.CropLeft   or "",
        settings.CropRight  or "",
        settings.CropTop    or "",
        settings.CropBottom or "",
        settings.CropAngle  or "",
      }, "|")
    end

    local function getTransformSignature(photo)
      local settings = photo:getDevelopSettings()
      return table.concat({
        settings.PerspectiveUpright    or "",
        settings.PerspectiveVertical   or "",
        settings.PerspectiveHorizontal or "",
        settings.PerspectiveRotate     or "",
        settings.PerspectiveAspect     or "",
        settings.PerspectiveScale      or "",
        settings.PerspectiveX          or "",
        settings.PerspectiveY          or "",
      }, "|")
    end

    local function getSettingsSignature()
      return table.concat({
        tostring(prefs.screenScaling),
        tostring(prefs.pluginWindowDisplay),
        tostring(prefs.pluginWindowSize),
        tostring(prefs.photoViewAspectRatio),
        tostring(prefs.keyboardInput),
        tostring(prefs.truncateLongText),
        tostring(prefs.truncateLimit),
        tostring(prefs.straightenControls),
        tostring(prefs.taggingControls),
        tostring(prefs.keyboardLayout),
        tostring(prefs.displayMode),
        tostring(prefs.focusBoxColor),
        tostring(prefs.focusBoxSize),
        tostring(prefs.selectedAfPointColor),
        tostring(prefs.inactiveAfPointColor),
        tostring(prefs.faceSubjectColor),
        tostring(prefs.hideKofiControl),
      }, "|")
    end

    local floatingDialog = (prefs.secondScreenMode == true)

    local appName = GlobalDefs.appName
    if floatingDialog then
      appName = appName .. " " .. prefs.secondScreenBehavior
    end

    --[[----------------------------------------------------------------------------
      Helper used by all callbacks (keyboard shortcuts, navigation buttons,
      tagging-and-next, etc.) that previously closed the modal dialog via
      LrDialogs.stopModalWithResult(...).
      In the non-modal/floating dialog mode we set state variables that the wait
      loop in the main flow checks AND call the close handle that was provided by
      the onShow callback to actually dismiss the floating dialog window.
      (Without calling the close handle the window would stay open and a new one
      would be added on top with each iteration.)
    ------------------------------------------------------------------------------]]
    local function closeDialog(view, response)
      if floatingDialog then
        userResponse = response
        exitDialog = true
        if floatingDialogClose then
          local closeFn = floatingDialogClose
          floatingDialogClose = nil
          closeFn()
        end
      else
        LrDialogs.stopModalWithResult(view, response)
      end
    end

    local props = LrBinding.makePropertyTable(context)
    local LR5 = (LrApplication.versionTable().major == 5) -- or true -- to simulate running on LR5
    local LrC = (LrApplication.versionTable().major >= 8) -- or true -- to simulate running on LR < 7.4

    local rollAngleNA         = 'Roll: n/a'
    local rollAngleStraighten = 'Straighten'
    local rollAngleReset      = 'Reset'

    -- special Unicode characters used as replacement for icons
    local utfRightPointingTriangle = string.char(0xe2, 0x96, 0xb6)
    local utfLeftPointingTriangle  = string.char(0xe2, 0x97, 0x80)
    local utfLinkSymbol            = string.char(0xF0, 0x9F, 0x94, 0x97)
    local utfWhiteHeavyCheckMark   = string.char(0xE2, 0x9C, 0x85)
    local utfHeavyCheckMark        = string.char(0xE2, 0x9C, 0x94)
    local utfCrossMark             = string.char(0xE2, 0x9D, 0x8C)
    local utfKeycapDigitOne        = string.char(0x31, 0xef, 0xb8, 0x8f, 0xe2, 0x83, 0xa3)
    local utfKeycapDigitTwo        = string.char(0x32, 0xef, 0xb8, 0x8f, 0xe2, 0x83, 0xa3)
    local utfKeycapDigitThree      = string.char(0x33, 0xef, 0xb8, 0x8f, 0xe2, 0x83, 0xa3)
    local utfKeycapDigitFour       = string.char(0x34, 0xef, 0xb8, 0x8f, 0xe2, 0x83, 0xa3)
    local utfKeycapDigitFive       = string.char(0x35, 0xef, 0xb8, 0x8f, 0xe2, 0x83, 0xa3)
    local utfBlackLargeSquare      = string.char(0xe2, 0xac, 0x9b)
    local utfRedLargeSquare        = string.char(0xf0, 0x9f, 0x9f, 0xa5)
    local utfYellowLargeSquare     = string.char(0xf0, 0x9f, 0x9f, 0xa8)
    local utfGreenLargeSquare      = string.char(0xf0, 0x9f, 0x9f, 0xa9)
    local utfBlueLargeSquare       = string.char(0xf0, 0x9f, 0x9f, 0xa6)
    local utfPurpleLargeSquare     = string.char(0xf0, 0x9f, 0x9f, 0xaa)
    local utfDegree                = string.char(194, 176)
    local buttonNextImage = "Next image " .. utfRightPointingTriangle
    local buttonPreviousImage      =  utfLeftPointingTriangle .. " Previous image"
    local taggingSymbols = {
      checkMark   = { WIN = utfHeavyCheckMark,   MAC = utfWhiteHeavyCheckMark },
      crossMark   = { WIN = utfCrossMark,        MAC = utfCrossMark           },
      digitOne    = { WIN = "1",                 MAC = utfKeycapDigitOne      },
      digitTwo    = { WIN = "2",                 MAC = utfKeycapDigitTwo      },
      digitThree  = { WIN = "3",                 MAC = utfKeycapDigitThree    },
      digitFour   = { WIN = "4",                 MAC = utfKeycapDigitFour     },
      digitFive   = { WIN = "5",                 MAC = utfKeycapDigitFive     },
      colorRed    = { WIN = utfBlackLargeSquare, MAC = utfRedLargeSquare      },
      colorYellow = { WIN = utfBlackLargeSquare, MAC = utfYellowLargeSquare   },
      colorGreen  = { WIN = utfBlackLargeSquare, MAC = utfGreenLargeSquare    },
      colorBlue   = { WIN = utfBlackLargeSquare, MAC = utfBlueLargeSquare     },
      colorPurple = { WIN = utfBlackLargeSquare, MAC = utfPurpleLargeSquare   },
    }

    local function taggingSymbol(key, overridePlatform)
      local platform = WIN_ENV and "WIN" or "MAC"
      local os = overridePlatform or platform
      local entry = taggingSymbols[key]
      if not entry then return "#" end
      return entry[os]
    end

    local function logAppInfo()
      -- Extend logfile header with application level information

      -- Update information
      local isUpdateAvailable, latestVersion = FocusPointPrefs.isUpdateAvailable()
      if isUpdateAvailable then
        Log.logInfo("System", "Update to version " .. latestVersion .. " available")
      end

      -- Windows display scaling level
      if WIN_ENV then
        Log.logInfo("System", "Display scaling level " ..
                math.floor(100/FocusPointPrefs.getDisplayScaleFactor() + 0.5) .. "%")
      end

      local display = FocusPointPrefs.getPluginWindowDisplay(prefs.pluginWindowDisplay)
      Log.logInfo("System", string.format(
       "Display size: %s x %s. Plugin window size: %s (%sx)",
          display.width,  display.height, FocusPointPrefs.getPluginWindowSize(), FocusPointPrefs.getPluginWindowScale()))

    end

    -- Get the active photo plus additionally selected photos
    local targetPhoto    = catalog:getTargetPhoto()
    local selectedPhotos = catalog:getTargetPhotos()

    -- LrSelection namespace is supported only in SDK 6.0
    if not LR5 then LrSelection = import "LrSelection" end

    local function getPositionInSelection(target, selected)
      -- Find 'current' index of 'target' photo in 'selected' photos
      for i, photo in ipairs(selected) do
        if photo == target then
         current = i
         break
        end
      end
      return current
    end

    local function needSyncWithFilmStrip()
      local result = false
      local activePhoto = catalog:getTargetPhoto()
      if targetPhoto ~= activePhoto then
        -- plugin and film strip are out of sync (e.g. after a shift-digit shortcut operation)
        -- -> make the film strip's photo the 'next' one for the plugin
        targetPhoto = activePhoto
        result = true
      end
      return result
    end

    local function nextPhoto()
      -- Advance to the next photo of user selection or film strip (if only a single image was selected)
      local function nextPhotoOfSelection()
        current = (current % #selectedPhotos) + 1
        targetPhoto = selectedPhotos[current]
      end
      local function nextPhotoOfFilmStrip()
        local activePhoto = catalog:getTargetPhoto()
        if targetPhoto ~= activePhoto then
          -- plugin and film strip are out of sync (e.g. after a shift-digit shortcut operation)
          -- -> make the film strip's photo the 'next' one for the plugin
          targetPhoto = activePhoto
        else
          -- Advance to the next photo in film strip
          LrSelection.nextPhoto()
          targetPhoto = catalog:getTargetPhoto()
        end
      end
      if floatingDialog then
        nextPhotoOfFilmStrip()
      else
        if #selectedPhotos > 1 then
          nextPhotoOfSelection()
        elseif not LR5 then
          nextPhotoOfFilmStrip()
        end
      end
    end

    local function previousPhoto()
      -- Advance to the previous photo of user selection or film strip (if only a single image was selected)
      local function previousPhotoOfSelection()
        current = (current - 2) % #selectedPhotos + 1
        targetPhoto = selectedPhotos[current]
      end
      local function previousPhotoOfFilmStrip()
        local activePhoto = catalog:getTargetPhoto()
        if targetPhoto ~= activePhoto then
          -- plugin and film strip are out of sync (e.g. after a shift-digit shortcut operation)
          -- -> make the film strip's photo the 'next' one for the plugin
          targetPhoto = activePhoto
        else
          -- Advance to the previous photo in film strip
          LrSelection.previousPhoto()
          targetPhoto = catalog:getTargetPhoto()
        end
      end
      if floatingDialog then
        previousPhotoOfFilmStrip()
      else
        if #selectedPhotos > 1 then
          previousPhotoOfSelection()
        elseif not LR5 then
          previousPhotoOfFilmStrip()
        end
      end
    end

--[[----------------------------------------------------------------------------
    Execution entry point
------------------------------------------------------------------------------]]

    -- Initialize logging, log system level information
    Log.initialize()

    -- To avoid nil pointer errors in case of "dirty" installation (copy new over old files)
    FocusPointPrefs.InitializePrefs(prefs)

    -- Set scale factor for sizing of dialog window
    if WIN_ENV then
      FocusPointPrefs.setDisplayScaleFactor()
    end

    -- Start version check for plugin updates
    FocusPointPrefs.startVersionCheck()

    -- Log applicaton level information (includes scale factor and app window size)
    logAppInfo()

    -- only on WIN (issue #199):
    -- if launched in Develop module switch to Library to enforce that a preview of the image is available
    -- must switch to loupe view because only in this view previews will be rendered
    -- perform module switch as early as possible to give Library time to create a preview if none exists
    if WIN_ENV and LrC
    and prefs.displayMode == FocusPointPrefs.displayModePreview
    and not prefs.secondScreenMode then
      LrApplicationView = import 'LrApplicationView'
      local moduleName = LrApplicationView.getCurrentModuleName()
      if moduleName == "develop" then
        LrApplicationView.switchToModule("library")
        LrApplicationView.showView("loupe")
        switchedToLibrary = true
        local waited = 0
        while LrApplicationView.getCurrentModuleName() ~= "library" and waited < 5.0 do
          LrTasks.sleep(0.2)
          waited = waited + 0.2
        end
      end
    end

    local function inputFieldWidth()
      if     prefs.keyboardInput == FocusPointPrefs.kbdInputInvisible then return 1
      elseif prefs.keyboardInput == FocusPointPrefs.kbdInputSmall     then return 25
      else                                                                 return 50
      end
    end

    local function inputFieldHeight()
      if prefs.keyboardInput == FocusPointPrefs.kbdInputInvisible then
        return 1  -- minimum height in px
      else
        return nil -- automatic
      end
    end

    -- Forward reference
    local straightenControlHandler

    local function straightenAndRefresh(view)
      if straightenBusy then return else straightenBusy = true end
      LrTasks.startAsyncTask(function()
        local success = straightenControlHandler(targetPhoto)
        straightenBusy = false
        if success then
          closeDialog(view, "refresh")
        end
      end)
    end

    -- Switch between display modes
    local lastDisplayMode = prefs.displayMode

    local function displayModeAction(view)
      if prefs.displayMode == lastDisplayMode then
        return
      end
      lastDisplayMode = prefs.displayMode
      closeDialog(view, "refresh")
    end

    local function kbdShortcutInputField()
      local f = LrView.osFactory()
      local previewText  = ""
      local prevTextLen  = 0
      props.shortcutText = ""
      return f:edit_field {
        value = LrView.bind('shortcutText', props),
        width = inputFieldWidth(),
        height = inputFieldHeight(),
        border_enabled = false, -- optionally suppress borders
        immediate = true,
            validate = function(view, text)
          --[[
            Use the validate() function to interpret user keystrokes as shortcuts
            BUT, attention: for each keystoke, validate() is called twice!!
            1. "Preview" validation - non-committal check, to preview the proposed change of text
            2. "Commit"  validation - actual update, to commit the change in the UI
            3. Having two phases is pointless, because 'text' is the same and function result doesn't make a difference
            => need to detect "Preview" vs "Commit" and skip one if this, otherwise shortcuts will be executed twice
                   e.g. 'next' will go the next but one, 'previous' to the penultimate image.
          --]]
          if text == previewText then
            -- call for "Commit" validation -> exit (because shortcut has already been processed in "Preview")
            Log.logDebug("FocusPoint",
              string.format("Shortcut input: Commit called with '%s'. Preview '%s'", text, previewText))
            previewText = ""  -- reset for next Preview
            return true
          else
            -- call for "Preview" validation -> save text and process
            Log.logDebug("FocusPoint",
                string.format("Shortcut input: Preview called with '%s'. Preview '%s'", text, previewText))
            previewText = text
          end

          -- Get the most recently entered character
          local char = Utf8.last_char(text)
          Log.logDebug("FocusPoint", string.format("Shortcut input: c = '%s'", char))
          Log.logDebug("FocusPoint", string.format("Text length: text = '%s', previous = '%s'", Utf8.len(text), prevTextLen))
          if not char or char == "" or Utf8.len(text) < prevTextLen then
            prevTextLen = Utf8.len(text)
            return true
          end
          prevTextLen = Utf8.len(text)
          --------------------------------------------------------------------------------------
          -- Parse character and perform designated operation if it is a shortcut
          -- Tagging operations: flagging / rating / coloring
          -- Note: this is not supported for LR5 (no LrSelection before SDK 6.0)
          --
          -- IMPORTANT:
          -- Do this before parsing other shortcut characters, to prioritize flagging!
          -- E.g. on German-Swiss keyboards, Shift-1 produces '+' which collides with 'next'.
          -- There are other options for the 'next' keyboard shortcut, but not for Shift-1.
          --
          -- ATTENTION:
          -- Shift-digit combinations must not be used when the plugin is run on a single photo !!!
          -- The triggered action causes LR to shift the selection focus to the next photo in the
          -- film strip, while the plugin remains on the photo that was selected at the start.
          --------------------------------------------------------------------------------------
          if prefs.taggingControls and not LR5 then

            -- Pick photo
            if string.find(FocusPointPrefs.kbdShortcutsPick, char, 1, true) then
              LrSelection.flagAsPick()
              return true  -- done
            -- Pick photo and advance to next
            elseif string.find(FocusPointPrefs.kbdShortcutsPickNext, char, 1, true) then
              LrSelection.flagAsPick()
              closeDialog(view,"next")
            -- Reject photo
            elseif string.find(FocusPointPrefs.kbdShortcutsReject, char, 1, true) then
              if LrSelection.getFlag() ~= -1 then   -- reject
                LrSelection.flagAsReject()
              end
              return true  -- done
            -- Reject photo and advance to next
            elseif string.find(FocusPointPrefs.kbdShortcutsRejectNext, char, 1, true) then
              if LrSelection.getFlag() ~= -1 then   -- reject
                LrSelection.flagAsReject()
              end
              closeDialog(view,"next")
            -- Unflag photo
            elseif string.find(FocusPointPrefs.kbdShortcutsUnflag, char, 1, true) then
              LrSelection.removeFlag()
              return true  -- done
            -- Unflag photo and advance to next
            elseif string.find(FocusPointPrefs.kbdShortcutsUnflagNext, char, 1, true) then
              LrSelection.removeFlag()
              closeDialog(view,"next")
            end

            -- Rating a photo or assigning a color label to a photo
            -- Input of digits (unshifted/shifted top row keys) depends on intl keyboard layout!
            local digit, shifted = KeyboardLayout.mapTypedCharToDigit(char, prefs.keyboardLayout)
            Log.logDebug("FocusPoint",
              string.format(
                "Map char to digit: char '%s', digit '%s', shifted '%s' ", char, digit, shifted))
            if digit then
              if digit <= 5 then
                -- Rating
                LrSelection.setRating(digit)
              else
                -- Coloring
                if     digit == 6 then LrSelection.toggleRedLabel()
                elseif digit == 7 then LrSelection.toggleYellowLabel()
                elseif digit == 8 then LrSelection.toggleGreenLabel()
                elseif digit == 9 then LrSelection.toggleBlueLabel()
                end
              end
              if shifted then
                closeDialog(view, "next")
              elseif needSyncWithFilmStrip() then
                closeDialog(view, "sync")
              else
              end
              return true  -- done
            end
          end

          --------------------------------------------------------------------------------------
          -- Parse character and perform designated operation if it is a shortcut
          -- Basic operations: Next, Previous, User Manual, Help on Focus Results, Check Log, Close
          --------------------------------------------------------------------------------------
          -- Next image
          if string.find(FocusPointPrefs.kbdShortcutsNext, char, 1, true) then
            closeDialog(view, "next")
            return true  -- done
          -- Previous image
          elseif string.find(FocusPointPrefs.kbdShortcutsPrev, char, 1, true) then
            closeDialog(view,"previous")
            return true  -- done
          -- Straighten image
          elseif string.find(FocusPointPrefs.kbdShortcutsStraighten, char, 1, true) then
            if props.rollAngleActionEnabled then
              straightenAndRefresh(view)
              return true
            end
          -- Reset straighten image
          elseif string.find(FocusPointPrefs.kbdShortcutsStraightenReset, char, 1, true) then
            if props.rollAngleActionEnabled then
              straightenAndRefresh(view)
              return true
            end
          -- Resize plugin window
          elseif string.find(FocusPointPrefs.kbdShortcutsSizeUp, char, 1, true) then
            if prefs.pluginWindowSize < FocusPointPrefs.pluginWindowSizeMax then
              FocusPointPrefs.upsizePluginWindow()
              closeDialog(view,"refresh")
            end
          elseif string.find(FocusPointPrefs.kbdShortcutsSizeDown, char, 1, true) then
            if prefs.pluginWindowSize > FocusPointPrefs.pluginWindowSizeMin then
              FocusPointPrefs.downsizePluginWindow()
              closeDialog(view,"refresh")
            end
          -- Display mode Direct
          elseif string.find(FocusPointPrefs.kbdShortcutsDirectMode, char, 1, true) then
            prefs.displayMode = FocusPointPrefs.displayModeDirect
            displayModeAction(view)
          -- Display mode Preview
          elseif string.find(FocusPointPrefs.kbdShortcutsPreviewImage, char, 1, true)
          and WIN_ENV then  -- @TODO: remove platform condition once ImageMagick is working on Mac as well
--        and MAC_ENV then  -- to test test MAC behaviour on WIN
            prefs.displayMode = FocusPointPrefs.displayModePreview
            displayModeAction(view)
          -- Display mode Export
          elseif string.find(FocusPointPrefs.kbdShortcutsExportImage, char, 1, true)
          and WIN_ENV then -- @TODO: remove platform condition once ImageMagick is working on Mac as well
--        and MAC_ENV then  -- to test test MAC behaviour on WIN
            prefs.displayMode = FocusPointPrefs.displayModeExport
            displayModeAction(view)
          -- Open user manual
          elseif string.find(FocusPointPrefs.kbdShortcutsUserManual, char, 1, true) then
            LrTasks.startAsyncTask(function() LrHttp.openUrlInBrowser(FocusPointPrefs.urlUserManual) end)
            return true  -- done
          -- Open FAQ
          elseif string.find(FocusPointPrefs.kbdShortcutsHelpFAQ, char, 1, true) then
            LrTasks.startAsyncTask(function() LrHttp.openUrlInBrowser(FocusPointPrefs.urlFAQ) end)
            return true  -- done
          -- Help on keyboard shortcuts
          elseif string.find(FocusPointPrefs.kbdShortcutsHelpOnShortcuts, char, 1, true) then
            LrTasks.startAsyncTask(function() LrHttp.openUrlInBrowser(FocusPointPrefs.urlkbdShortcuts) end)
            return true  -- done
          -- Help on focus results
          elseif string.find(FocusPointPrefs.kbdShortcutsHelpOnFocusResults, char, 1, true) then
            FocusInfo.openHelpOnFocusResults()
            return true  -- done
          -- Check log
          elseif string.find(FocusPointPrefs.kbdShortcutsCheckLog, char, 1, true) then
            if prefs.loggingLevel ~= "NONE" then
              Utils.openFileInApp(Log.getLogFileName())
            end
            return true  -- done
          -- Close
          elseif string.find(FocusPointPrefs.kbdShortcutsClose, char, 1, true)
          or (MAC_ENV and char == ".") then
            closeDialog(view,"ok")
          end
          -- always return true; in case of false the entire text is displayed in red color if visible
          return true
        end,
      }
    end

    local function buildKbdShortcutInput()
      local f = LrView.osFactory()
      if prefs.keyboardInput == FocusPointPrefs.kbdInputInvisible
      or prefs.keyboardInput == FocusPointPrefs.kbdInputSmall then
        -- display only the input field
        return f:row {
          kbdShortcutInputField()
        }
      else
        return f:row{
          -- display the input field and text label as explanation
          spacing = 0,
          kbdShortcutInputField(),
          f:static_text{
            title = "  <- Input for",
            tooltip = "Place the cursor in this field to enable keyboard shortcuts",
            font  = "<system/small>",
          },
          f:static_text {
            title = "keyboard shortcuts " .. utfLinkSymbol,
            font  = "<system/small>",
            tooltip = "Learn how to use the plugin's keyboard shortcuts and familiarize yourself with its limitations and restrictions (K)",
            text_color = LrColor(0, 0.25, 1),
            immediate = true,
            mouse_down = function()
              LrTasks.startAsyncTask(function()
                LrHttp.openUrlInBrowser(FocusPointPrefs.urlkbdShortcuts)
              end)
            end,
          },
        }
      end
    end

    local function whatsNewFAQ()
      local f = LrView.osFactory()

      return f:row {
        spacing = 0,
        f:static_text {
          title = "What's new? " .. utfLinkSymbol,
          tooltip = "Open description of new features in V4",
          text_color = LrColor(0, 0.25, 1),
          immediate = true,
          mouse_down = function()
            LrTasks.startAsyncTask(function()
              LrHttp.openUrlInBrowser(FocusPointPrefs.urlNewFeatures)
            end)
          end,
        },
        f:spacer { width = 16 },
        f:static_text {
          title = "Need help? " .. utfLinkSymbol,
          tooltip = "Open the FAQ - Frequently Asked Questions (H)",
          text_color = LrColor(0, 0.25, 1),
          immediate = true,
          mouse_down = function()
            LrTasks.startAsyncTask(function()
              LrHttp.openUrlInBrowser(FocusPointPrefs.urlFAQ)
            end)
          end,
        },
      }
    end

    local function displayModeSelector()
      local f = LrView.osFactory()
      local bind = LrView.bind

      return f:row {
        -- display the input field and text label as explanation
        spacing = 0,
        f:static_text {
          title = "Display mode:",
          tooltip = "Select how Focus Point Viewer obtains and displays the photo.\n" ..
                    "Each mode offers a different balance of speed, image quality, and reliability.",
          font  = "<system/small>",
        },

        f:spacer { width = 8 },

        f:radio_button {
          title = "Direct",
          tooltip = "Direct View (D)\n" ..
                    "Displays the photo directly through Lightroom's Develop rendering engine.\n" ..
                    "Reflects Lightroom edits in real time.",
          font  = "<system/small>",
          bind_to_object = prefs,
          value = bind("displayMode"),
          checked_value = FocusPointPrefs.displayModeDirect,
          action = displayModeAction,
        },

        f:spacer { width = 8 },

        f:radio_button {
          title = "Preview",
          tooltip = "Preview Image (V)\n" ..
                    "Uses an existing preview from Lightroom's preview cache.\n" ..
                    "Fast, but depends on preview availability and refresh timing.",
          font  = "<system/small>",
          bind_to_object = prefs,
          value = bind("displayMode"),
          checked_value = FocusPointPrefs.displayModePreview,
          enabled = WIN_ENV,   -- @TODO: remove platform condition once ImageMagick is working on Mac as well
--        enabled = MAC_ENV,   -- to test test MAC behaviour on WIN
          action = displayModeAction
        },

        f:spacer { width = 8 },

        f:radio_button {
          title = "Export",
          tooltip = "Export Image (E)\n" ..
                    "Uses Lightroom's Export feature to create a JPEG image.\n" ..
                    "Slower, but provides reliable and consistent results.",
          font  = "<system/small>",
          bind_to_object = prefs,
          value = bind("displayMode"),
          checked_value = FocusPointPrefs.displayModeExport,
          enabled = WIN_ENV,   -- @TODO: remove platform condition once ImageMagick is working on Mac as well
--        enabled = MAC_ENV,   -- to test test MAC behaviour on WIN
          action = displayModeAction
        },
      }
    end

    local function navigationControls()
      local f = LrView.osFactory()
      return f:row {
        margin = 0,
        spacing = 0,     -- removes uniform spacing; we control it manually
        f:push_button {
          title = buttonPreviousImage,
          tooltip = "Load previous image from selection (-)",
          enabled = #selectedPhotos > 1 or not LR5,
          action = function(button)
            -- Prevent multiple executions - known LrC SDK quirk!
            if clicked then return else clicked = true end
            closeDialog(button,"previous")
          end
        },
        f:spacer { width = 10 }, -- space before the file name
        f:static_text {
          margin = 0,
          title   = LrView.bind {key = "fileName",        object = props},
          tooltip = LrView.bind {key = "fileNameTooltip", object = props},
        },
        f:spacer { width = 5 },  -- space before the next button
        f:push_button {
          title = buttonNextImage,
          tooltip = "Load next image from selection (Space bar, +)",
          enabled = #selectedPhotos > 1 or not LR5,
          margin = 0,
          action = function(button)
            -- Prevent multiple executions - known LrC SDK quirk!
            if clicked then return else clicked = true end
            -- set index to next image, wrap around at end of list
            closeDialog(button,"next")
          end
        },
      }
    end

    local function taggingControls()
      local f = LrView.osFactory()

      local function setRating (rating)
        if rating == LrSelection.getRating() then
          -- clear existing rating
          rating = 0
        end
        LrSelection.setRating(rating)
      end

      if not prefs.taggingControls or LR5 then return LrView.kIgnoredView end

      return f:row{
        spacing = 0,
        --------------------------------------------------------------------
        -- Flagging controls
        --------------------------------------------------------------------
        f:static_text {
          title = taggingSymbol("checkMark"),
          text_color = LrColor(0, 0.66, 0),
          font = "<system/bold>",
          tooltip = "Flag as Pick (P)",
          mouse_down = function()
            if LrSelection.getFlag() == 1 then   -- pick
              LrSelection.removeFlag()
            else
              LrSelection.flagAsPick()
            end
          end,
        },
        f:static_text {
          title = taggingSymbol("crossMark"),
          text_color = LrColor("red"),
          font = "<system/bold>",
          tooltip = "Set as Rejected (X)",
          mouse_down = function()
            if LrSelection.getFlag() == -1 then  -- reject
              LrSelection.removeFlag()
            else
              LrSelection.flagAsReject()
            end
          end,
        },
        --------------------------------------------------------------------
        -- Rating controls
        --------------------------------------------------------------------
        f:spacer { width = 10 },
        f:static_text {
          title = taggingSymbol("digitOne"),
          tooltip = "Set rating (1)",
          mouse_down = function() setRating(1) end,
        },
        f:static_text {
          title = taggingSymbol("digitTwo"),
          tooltip = "Set rating (2)",
          mouse_down = function() setRating(2) end,
        },
        f:static_text {
          title = taggingSymbol("digitThree"),
          tooltip = "Set rating (3)",
          mouse_down = function() setRating(3) end,
        },
        f:static_text {
          title = taggingSymbol("digitFour"),
          tooltip = "Set rating (4)",
          mouse_down = function() setRating(4) end,
        },
        f:static_text {
          title = taggingSymbol("digitFive"),
          tooltip = "Set rating (5)",
          mouse_down = function() setRating(5) end,
        },
        --------------------------------------------------------------------
        -- Color controls
        --------------------------------------------------------------------
        f:spacer { width = 10 },
        f:static_text {
          title = taggingSymbol("colorRed"),
          text_color = LrColor(240/255, 80/255, 80/255),
          tooltip = "Set red label (6)",
          mouse_down = function()
            LrSelection.toggleRedLabel()
          end,
        },
        f:static_text {
          title = taggingSymbol("colorYellow"),
          text_color = LrColor(240/255, 230/255, 0),
          tooltip = "Set yellow label (7)",
          mouse_down = function()
            LrSelection.toggleYellowLabel()
          end,
        },
        f:static_text {
          title = taggingSymbol("colorGreen"),
          text_color = LrColor(90/255, 200/255, 75/255),
          tooltip = "Set green label (8)",
          mouse_down = function()
            LrSelection.toggleGreenLabel()
          end,
        },
        f:static_text {
          title = taggingSymbol("colorBlue"),
          text_color = LrColor(70/255, 135/255, 230/255),
          tooltip = "Set blue label (9)",
          mouse_down = function()
            LrSelection.toggleBlueLabel()
          end,
        },
        f:static_text {
          title = taggingSymbol("colorPurple"),
          text_color = LrColor(120/255, 80/255, 255/255),
          tooltip = "Set purple label",
          mouse_down = function()
            LrSelection.togglePurpleLabel()
          end,
        },
      }
    end

    local function initializeStraightenControl(photo)

      local function formatAngle(x)
        local str = string.format("%+0.1f", x)
        -- Matches either +0.0 or -0.0 and replaces it with just 0.0
        return str:gsub("([%-%+])0%.0", "0.0")
      end

      -- Retrieve crop information from Develop settings
      props.crop              = Crop.ofPhoto(photo)
      props.cropAngle         = props.crop.a
      props.cropAngleText     = string.format("Crop: %s%s", formatAngle(props.cropAngle), utfDegree)
      props.cropAngleTooltip  = "Angle of current crop"

      -- Retrieve Transform information from Develop settings
      if Straighten.hasTransform(photo) then
        props.transformSettings = Straighten.getTransformSettings(photo)
        props.transformText     = "Transform"
        props.transformTooltip  = "Photo has Transform settings applied"
      else
        props.transformSettings = nil
        props.transformText     = ""
        props.transformTooltip  = ""
      end

      -- Retrieve RollAngle information from metadata, normalize and create text controls
      -- Note: props.rollAngle is same as -straightenAngle used in the code handling batch mode straightening!
      local cameraRollAngle, status, message = Straighten.getRollAngleCW(photo, metadata)
      if (status == Straighten.WARNING) or (status == Straighten.ERROR) then
        -- Roll angle information not available for this photo
        props.rollAngle        = nil
        props.rollAngleText    = rollAngleNA
        props.rollAngleTooltip = message
      else
        -- Normalize roll angle with respect to different handling of landscape/portait formats by some makers
        props.rollAngle        = -Straighten.calculateStraightenAngle(cameraRollAngle)
        props.rollAngleText    = string.format("Roll: %s%s", formatAngle(props.rollAngle), utfDegree)
        props.rollAngleTooltip = "Camera angle at the time of capture"
      end
    end

    function straightenControlHandler(photo)

      --[[
        Handle 'Reset':
        Resets the result of a previous 'Straighten' action by either
        - restoring the previous Crop and Transform settings if the photo was straightened in the same session, or
        - reverting the Straighten Angle if the photo was straightened in a previous session
      --]]

      if props.rollAngleAction == rollAngleReset then

        local restored = false
        catalog:withWriteAccessDo("Undo Straighten Images", function()

          -- Restore previous Transform settings
          if undoTransforms[photo.localIdentifier] then
            -- original Transform settings were saved by the preceding Straighten operation
            Straighten.applyTransformSettings(
              photo, undoTransforms[photo.localIdentifier],"Restore Transform settings")

            -- Remove the table entry to avoid it growing over time
            undoTransforms[photo.localIdentifier] = nil

            restored = true
          end

          -- Restore previous Crop setting
          if undoCrops[photo.localIdentifier] then
            -- original crop was saved by the preceding Straighten operation
              Crop.apply(undoCrops[photo.localIdentifier], photo, "Restore Crop")

            -- Remove the table entry to avoid it growing over time
            undoCrops[photo.localIdentifier] = nil

            restored = true
          end
        end)

        -- If neither Crop nor Transform settings were available we just revert the roll angle correction
        if not restored then
          if not Straighten.straightenImage(photo, props.rollAngle, "Undo Roll Angle Correction") then
            LrDialogs.message("Straightening could not be undone")
          end
          return true
        end

        return true
      end

      --[[
        Handle 'Straighten':
        1. Check if all conditions given by the settings in 'Straightening Options' are met.
        2. Save current Crop and Transform settings for later Reset in the same session.
        3. Reset current Crop and Transform settings and apply the Straighten Angle.
      --]]

      -- Check whether Transform operations have been applied to this photo
      local photoTransformed = Straighten.hasTransform(photo)

      if Utils.floatsEqual(-props.rollAngle, props.cropAngle) then
        LrDialogs.message(
          "Straightening not applied",
          "The photo has already been straightened")
        return false
      end

      if photoTransformed then
        if not prefs.overwriteTransform then
          LrDialogs.message(
            "Straightening not applied",
            "Transform settings have already been applied to this photo.\n\n" ..
            "Enable 'Overwrite existing Transform settings' if you want Focus Points to reset them automatically."
          )
          return false
        end
        if prefs.overwriteTransformWarning then
          if LrDialogs.confirm(
            "Overwrite existing Transform settings?",
            "Existing Transform settings will be reset before straightening.",
            "Overwrite",
            "Cancel"
          ) == "cancel" then
            return false
          end
        end
      end

      if props.cropAngle ~= 0 then
        if not prefs.overwriteCropAngle then
          LrDialogs.message(
            "Straightening not applied",
            "A non-zero crop angle exists for this photo.\n\n" ..
            "Enable 'Overwrite existing crop angle' if you want Focus Points to reset this automatically."
          )
          return false
        end
        if prefs.overwriteCropAngleWarning then
          if LrDialogs.confirm(
            "Overwrite existing Crop Angle setting?",
            "Existing Crop Angle setting will be reset before straightening.",
            "Overwrite",
            "Cancel"
          ) == "cancel" then
            return false
          end
        end
      end

      if prefs.straightenLimits and
      ((math.abs(props.rollAngle) < prefs.straightenLimitLow) or
       (math.abs(props.rollAngle) > prefs.straightenLimitHigh)) then
        LrDialogs.message(
          "Straightening not applied",
          "Roll angle exceeds user-defined limits.\n\n" ..
          "To adjust the limits, go to the 'Straightening' options on the plugin's settings page."
        )
        return false
      end

      -- Preserve the original crop the first time Straighten is applied
      -- so that Reset can restore the exact previous crop later
      undoCrops[photo.localIdentifier] = undoCrops[photo.localIdentifier] or props.crop

      -- Preserve the original Transform settings so Reset can use this later
      undoTransforms[photo.localIdentifier] = undoTransforms[photo.localIdentifier] or props.transformSettings

      -- Reset existing Transform settings and crop angle before straightening
      catalog:withWriteAccessDo("Straighten Images", function()
        if props.cropAngle ~= 0 then
          Crop.photoReset(photo, "Reset Crop")
        end
        if photoTransformed then
          Straighten.resetTransformSettings(photo,"Reset Transform settings")
        end
      end)

      if Straighten.straightenImage(photo, -props.rollAngle) then
        return true
      else
        LrDialogs.message("Straightening could not be applied", "An internal error occurred")
      end

      return false
    end

    local function straightenControl()
      local f = LrView.osFactory()
      local status = {
        { text = rollAngleStraighten, tooltip = "Apply roll angle correction to straighten image (S)", color = LrColor("red") },
        { text = rollAngleReset,      tooltip = "Undo straightening (R)", color = LrColor(0, 0.66, 0) },
        { text = rollAngleStraighten, tooltip = "", color = LrColor("black") },
      }

      if not prefs.straightenControls or LR5 then return LrView.kIgnoredView end

      -- Button title, tooltip, and enabled state are all set from condition at dialog-construction time.
      -- Which is fine because the dialog needs to be created freshly for every image.
      local condition = 1
      if not props.rollAngle or Utils.floatsEqual(props.rollAngle, 0) then
        condition = 3
      elseif Utils.floatsEqual(props.rollAngle, -props.cropAngle) then
        condition = 2
      end

      props.rollAngleAction        = status[condition].text
      props.rollAngleActionEnabled = (condition ~= 3) and not Utils.floatsEqual(props.rollAngle, 0)

      local function transformIndicator()
        if props.transformSettings ~= nil then
          return f:static_text {
            margin = 0,
            title   = LrView.bind {key = "transformText",    object = props},
            tooltip = LrView.bind {key = "transformTooltip", object = props},
            text_color = status[condition].color,
          }
        else
          return LrView.kIgnoredView
        end
      end

      return f:row {
        margin = 0,
        spacing = 0,
        f:static_text {
          margin = 0,
          title   = LrView.bind {key = "rollAngleText",    object = props},
          tooltip = LrView.bind {key = "rollAngleTooltip", object = props},
          text_color = status[condition].color,
        },
        f:static_text {
          margin = 0,
          title   = LrView.bind {key = "cropAngleText",    object = props},
          tooltip = LrView.bind {key = "cropAngleTooltip", object = props},
          text_color = status[condition].color,
        },
        transformIndicator(),
        f:spacer { width = 5 },  -- space before the button
        f:push_button {
          title   = status[condition].text,
          tooltip = status[condition].tooltip,
          enabled = props.rollAngleActionEnabled,
          margin  = 0,
          action = function(button)
            -- Prevent multiple executions - known LrC SDK quirk!
            straightenAndRefresh(button)
          end
        },
      }
    end

    local function kofiControl()
      local f = LrView.osFactory()
      if prefs.hideKofiControl then
        return f:spacer{width = 10}
      end
      return f:row{
        spacing = 0,
        f:picture {
          value = _PLUGIN:resourceId("assets/icons/kofi.png"),
        },
        f:spacer { width = 5 },
        f:static_text {
          title = "Buy me a coffee! " .. utfLinkSymbol,
          text_color = LrColor("blue"),
          tooltip = "Click to make a donation on Ko-fi",
          immediate = true,
          mouse_down = function()
            LrTasks.startAsyncTask(function() LrHttp.openUrlInBrowser(FocusPointPrefs.urlKofi) end)
          end,
        },
      }
    end

    local function userManualControl()
      local f = LrView.osFactory()
      return f:row{
        spacing = 0,
        f:spacer{fill_horizontal = 1},  -- make the control appear right next to Close button
        f:static_text {
          title = "User Manual " .. utfLinkSymbol,
          text_color = LrColor("blue"),
            tooltip = "Click to open user documentation (M)",
          immediate = true,
          mouse_down = function()
            LrTasks.startAsyncTask(function() LrHttp.openUrlInBrowser(FocusPointPrefs.urlUserManual) end)
          end,
        },
      }
    end

    local function buildControlPanel()
      local f = LrView.osFactory()
      local result = f:row {
        margin_left = 0,
        spacing = 0,     -- removes uniform spacing; we control it manually
        navigationControls(),
        f:spacer { width = 20 },
        taggingControls(),
        f:spacer { width = 20 },
        straightenControl(),
        f:spacer { width = 20 },
        kofiControl(),
        f:spacer { width = 20 },
        userManualControl(),
        f:spacer { width = 5 },    -- space before 'Close' button
      }
      return result
    end

    local function setFileName(photo)
      if not photo then return end
      local utfEllipsis = string.char(0xE2, 0x80, 0xA6)
      local fileName = Utils.getPhotoFileName(photo)
      local tooltip
      if prefs.truncateLongText and Utf8.len(fileName) > prefs.truncateLimit then
          tooltip  = fileName
          fileName = Utf8.sub(fileName, 1, prefs.truncateLimit-1) .. utfEllipsis
        end
      if #selectedPhotos > 1 then
        fileName = fileName .. " (" .. current .. "/" .. #selectedPhotos .. ")"
      end
      props.fileName = fileName
      props.fileNameTooltip = tooltip or ""
    end

    local function runModalDialog()
      -- Create static containers for use in dialog
      local kbdShortcutInput = buildKbdShortcutInput()
      local controlPanel     = buildControlPanel()

      userResponse = LrDialogs.presentModalDialog {
        title = appName .. " (Version " .. GlobalDefs.pluginDisplayVersion .. ")",
        contents = FocusPointDialog.createDialog(
                     photoView, infoView, kbdShortcutInput, whatsNewFAQ(), displayModeSelector()),
        accessoryView = controlPanel,
--      save_frame = "FocusPointsModalDialogFrame",
--      resizable  = true,
        actionVerb = "Close",
        cancelVerb = "< exclude >",
      }
      return userResponse
    end

    local function runFloatingDialog()
      -- Create static containers for use in dialog
      local kbdShortcutInput = buildKbdShortcutInput()
      local controlPanel     = buildControlPanel()

      -- Reset per-iteration state for the floating dialog flow
      userResponse        = nil
      exitDialog          = false
      pendingNewPhoto     = nil
      floatingDialogClose = nil

      -- Bump the generation counter so any stale callbacks from a previous
      -- iteration's floating dialog become no-ops and don't corrupt the
      -- state of the current iteration.
      dialogIteration = dialogIteration + 1
      local myIteration = dialogIteration

      -- Helper that closes the currently shown floating dialog (if any).
      -- The close handle is provided by Lightroom via the onShow callback.
      local function dismissFloatingDialog()
        if floatingDialogClose then
          local closeFn = floatingDialogClose
          floatingDialogClose = nil
          closeFn()
        end
      end

      local function dialogContents()
        local f = LrView.osFactory()
        local leftMargin   =  9
        local rightMargin  =  3
        local topMargin    =  8
        local bottomMargin =  4

        local floatingContents = f:column {
            spacing = f:control_spacing(),

            -- top margin
            f:spacer { height = topMargin },

            -- main dialog area
            f:row {
              spacing = f:control_spacing(),
              -- left margin
              f:spacer { width = leftMargin },
              FocusPointDialog.createDialog(
                photoView, infoView, kbdShortcutInput, whatsNewFAQ(), displayModeSelector()),
              -- right margin
              f:spacer { width = rightMargin },
            },

            -- spacing before controls
            f:spacer { height = 0 },

            -- bottom controls
            f:row {
                spacing = f:control_spacing(),
                f:spacer { width = leftMargin },

                controlPanel,

                -- spacing before close button
                f:spacer { height = 8 },

                f:push_button {
                    title = "    Close    ",
                    action = function(button)
                      closeDialog(button,"ok")
                    end,
                },

                f:spacer { width = rightMargin },
            },

            -- bottom margin
            f:spacer { height = bottomMargin },

        }

        return floatingContents
      end

      local function requestRefresh()
        userResponse = "refresh"
        exitDialog = true
        dismissFloatingDialog()
      end


      LrTasks.startAsyncTask(function()

        local previousCropSignature      = getCropSignature(targetPhoto)
        local previousTransformSignature = getTransformSignature(targetPhoto)
        local previousSettingsSignature  = getSettingsSignature()

        while myIteration == dialogIteration do

          -- Give Lightroom a chance to process pending events
          LrTasks.yield()

          -- Did another callback already decide to close the dialog?
          if exitDialog then
            break
          end

          -- Have the plugin settings changed?
          if getSettingsSignature() ~= previousSettingsSignature
          then
            requestRefresh()
            break
          end

          -- Retrieve the current photo
          local currentPhoto = catalog:getTargetPhoto()
          if currentPhoto then

            -- Has the crop changed?
            local tool = LrDevelopController.getSelectedTool()
            if tool ~= "crop" then
              -- Don't check every change made in the crop tool; only check the end result.
              local ok, cropSignature = LrTasks.pcall(getCropSignature, currentPhoto)
              if ok then
                if cropSignature ~= previousCropSignature then
                  Log.logInfo("FocusPoint", "Crop changed. Reopening dialog.")
                  requestRefresh()
                  break
                end
              end
            end

            -- Have Transform operations been performed?
            local ok, transformSignature = LrTasks.pcall(getTransformSignature, currentPhoto)
            if ok then
              if transformSignature ~= previousTransformSignature then
                Log.logInfo("FocusPoint", "Transform settings changed. Reopening dialog.")
                requestRefresh()
                break
              end
            end
          else
            -- The current photo disappeared (typically because it was deleted).
            -- Wait for selectionChangeObserver() to receive Lightroom's updated selection.
            Log.logInfo("FocusPoint", "Photo vanished during polling (probably deleted by user)")
            break
          end

          -- Poll every 0.5 seconds
          LrTasks.sleep(0.5)
        end
      end)


      local currentPhoto = catalog:getTargetPhoto()

      if currentPhoto ~= targetPhoto
      or getCropSignature(targetPhoto)      ~= originalCropSignature
      or getTransformSignature(targetPhoto) ~= originalTransformSignature then
        return "refresh"
      end

     local displayInfo = import 'LrSystemInfo'.displayInfo()

      LrDialogs.presentFloatingDialog(_PLUGIN, {
        title = appName .. " (Version " .. GlobalDefs.pluginDisplayVersion .. ")",
        contents = dialogContents(),
        block_task = true,
        resizable = true,
        save_frame = "FocusPointsFloatingDialogFrame",
        -- onShow gives us the close/toFront handles for this dialog instance.
        -- We need 'close' to programmatically dismiss the window when the
        -- selection changes or a navigation/keyboard shortcut is used,
        -- otherwise a new window would be stacked on top of the old one
        -- on every iteration of the outer loop.
        onShow = function(callForward)
          if myIteration ~= dialogIteration then return end
          floatingDialogClose = callForward and callForward.close
        end,
        -- User closed the floating dialog via window close button:
        windowWillClose = function()
          if myIteration ~= dialogIteration then return end
          floatingDialogClose = nil  -- already closing, no need to call close()
          if not exitDialog then
            userResponse = "ok"
            exitDialog = true
          end
        end,
        -- The user changed photo selection in Lightroom's Library view.
        -- Refresh the plugin window with the newly selected photo.
        -- Note: setting catalog:setSelectedPhotos(targetPhoto, {}) below also
        -- triggers this observer; we filter that case via 'newPhoto ~= targetPhoto'.
        selectionChangeObserver = function()
          if myIteration ~= dialogIteration then return end
          if exitDialog then return end
          local newPhoto = catalog:getTargetPhoto()
          if newPhoto and newPhoto ~= targetPhoto then
            pendingNewPhoto = newPhoto
            userResponse = "selectionChanged"
            exitDialog = true
            -- Dismiss the current dialog so the outer repeat loop can
            -- present a freshly-built one for the newly selected photo.
            dismissFloatingDialog()
          end
        end,
      })
      -- Block this task here while the floating dialog is alive.
      -- Every callback that wants the dialog to close must set
      -- 'exitDialog = true' AND dismiss the floating dialog
      -- (closeDialog(), selectionChangeObserver, windowWillClose).
      while not exitDialog do
        LrTasks.sleep(0.1)
      end

      return userResponse
    end

    -- Find the index 'current' of the target photo in set of selectedPhotos
    current = getPositionInSelection(targetPhoto, selectedPhotos)

    local function activePhotoChanged()
      -- Returns whether the selected photo in Lightroom has been changed
      local activePhoto = catalog:getTargetPhoto()
      return floatingDialog
         and activePhoto and activePhoto ~= targetPhoto
    end

--[[----------------------------------------------------------------------------
    Main loop
------------------------------------------------------------------------------]]

    repeat
      -- Get logging ready for next photo
      Log.logInfo("FocusPoint", string.rep("=", 79))
      Log.resetErrorsWarnings()

      -- Start timer to measure the time taken to create the dialog
      startTimer = LrDate.currentTime()

      -- Save link to current photo, eg. as supplementary information in user messages
      GlobalDefs.currentPhoto = targetPhoto

      -- Update file name display
      setFileName(targetPhoto)

      -- Make the current photo the only selected one:
      -- otherwise potential flagging operations will apply to all selected photos
      if not floatingDialog then
        catalog:setSelectedPhotos(targetPhoto, {})
      end

      -- Save Crop and Transform settings for selected photo to detect whether there any updates while it is displayed
      originalCropSignature      = getCropSignature(targetPhoto)
      originalTransformSignature = getTransformSignature(targetPhoto)

      -- Build the views for the current photo. The 'Loading Data / Calculating
      -- Focus Point' progress dialog has been removed: in the new non-modal
      -- workflow it would flash up briefly each time the photo is changed in
      -- the Library view, which is distracting.
      photoView = nil
      infoView  = nil
      errorMsg  = nil

      repeat
        if targetPhoto:checkPhotoAvailability() then
          local photoW, photoH = FocusPointDialog.calculatePhotoViewDimens(targetPhoto)

          rendererTable = PointsRendererFactory.createRenderer(targetPhoto)
          if rendererTable then

            metadata = ExifUtils.readMetadataAsTable(targetPhoto)
            if activePhotoChanged() then
              userResponse = "refresh"
              break
            end

            if metadata then

              photoView = rendererTable.createPhotoView(targetPhoto, photoW, photoH, metadata)
              if activePhotoChanged() then
                rendererTable.cleanup()
                userResponse = "refresh"
                break
              end

              infoView = rendererTable.createInfoView(targetPhoto, props, metadata)
              if not (photoView and infoView) then
                errorMsg = "Internal error: Unable to create main window"
              end

              -- Update the roll and crop angle display
              initializeStraightenControl(targetPhoto)
            else
              errorMsg = "Unable to read the photo's metadata using ExifTool"
            end
          else
            -- just to have this case covered - normally this condition should not occur
            errorMsg = "Internal error: Unmapped points renderer"
          end
        else
          errorMsg = "Photo is not available. Make sure hard drives are attached and try again"
        end
      until true

      -- photoView should never be nil in the absence of a fatal error
      local skipMainWindow
      if not photoView then
        skipMainWindow = true
      end

      -- a fatal error has occured for the current image: ask user whether to "Exit" the plugin
      -- or "Continue" with the next image in multi-image mode (which means repeat in single-image mode)
      if errorMsg then
        local action = LrDialogs.confirm(errorMsg, Utils.getPhotoFileName(), "Continue", "Stop")
        if action == "cancel" then
          -- Stop plugin operation
          return
        else
          -- just skip the main window, continue with next image or retry for the current
          skipMainWindow = true
        end
      end

      if skipMainWindow then
        -- A fatal error has occured for the current image, "Exit" the plugin operation or
        -- "Continue" with the next image as per last user response
        if userResponse == "previous" then
          previousPhoto()
        else
          nextPhoto()
        end
      else

        -- Write the final log entries for this photo before opening the dialog window
        stopTimer = LrDate.currentTime()
        Log.logInfo("FocusPoint", string.format(
          "Open Dialog (%.2f seconds, mode=%s, source=%s)",
          stopTimer-startTimer,
          FocusPointPrefs.displayModeName[prefs.displayMode],
          FocusPointPrefs.displayModeName[rendererTable.imageSource]))

        clicked = false

        if floatingDialog then
          userResponse = runFloatingDialog()
        else
          userResponse = runModalDialog()
        end

        if userResponse == "next" then
          nextPhoto()
        elseif userResponse == "previous" then
          previousPhoto()
        elseif userResponse == "selectionChanged" and pendingNewPhoto then
          -- Make the photo selected in Library the next one to be displayed
          targetPhoto = pendingNewPhoto
          -- If the new photo happens to be in the original 'selectedPhotos' set,
          -- update the running index so navigation stays consistent.
          for i, photo in ipairs(selectedPhotos) do
            if photo == pendingNewPhoto then
              current = i
              break
            end
          end
        else
          -- userResponse == "refresh" -> refresh display for this photo
        end

        -- Clean up
        rendererTable.cleanup()

        -- Close the plugin if user closed the dialog window
        exitPlugin = (userResponse == "ok") or (userResponse == "cancel")
      end

      -- Clean log for next photo if in AUTO mode
      if not exitPlugin and prefs.loggingLevel == "AUTO" then
        Log.initialize()
        logAppInfo()
      end
    until exitPlugin

    -- Restore the original selection of photos when the plugin was started
    if #selectedPhotos > 1 and not LR5 then
      catalog:setSelectedPhotos(targetPhoto, selectedPhotos)
    end
    -- Return to Develop modul if the plugin has been started from there
    if WIN_ENV and switchedToLibrary then
      LrApplicationView.switchToModule("develop")
    end

    -- Let LR breathe to do garbage collection
    for _ = 1, 5 do
      LrTasks.yield()
    end

  end)
end

LrTasks.startAsyncTask( showFocusPoint )

return FocusPoint
