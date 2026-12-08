--[[
  Copyright © 2026 Karsten Gieselmann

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
  FocusInfo.lua

  Purpose of this module:
  - Build the view structure that contains textual information about the photo
  - Provide helper functions to the delegates modules to create maker specific
    views structures (maker specific Image/Shooting Info extensions, Focus Info)
------------------------------------------------------------------------------]]
local FocusInfo = {}

-- Imported LR namespaces
local LrColor              = import  'LrColor'
local LrHttp               = import  'LrHttp'
local LrPrefs              = import  'LrPrefs'
local LrStringUtils        = import  'LrStringUtils'
local LrTasks              = import  'LrTasks'
local LrView               = import  'LrView'

-- Required Lua definitions
local DefaultDelegates     = require 'DefaultDelegates'
local ExifUtils            = require 'ExifUtils'
local FocusPointPrefs      = require 'FocusPointPrefs'
local Log                  = require 'Log'
local Utf8                 = require 'Utf8'
local Utils                = require 'Utils'

-- Public variables ------------------------------------------------------------

FocusInfo.missingMetadata           = false
FocusInfo.cameraMakerSupported      = false
FocusInfo.cameraModelSupported      = false
FocusInfo.makerNotesFound           = false
FocusInfo.manualFocusUsed           = false
FocusInfo.focusPointsInFocus        = false
FocusInfo.focusPointsNotVisible     = false
FocusInfo.severeErrorEncountered    = false

FocusInfo.msgImageFileNotOoc        = "Image file not created in-camera"

FocusInfo.cropMode                  = false

-- Local variables -------------------------------------------------------------

-- Data structure to handle display of the focus point display status

-- Success and Warning codes
local statusFocusPointsDetected     =   1
local statusFocusPointsNotVisible   =   2
local statusFocusPointsMisaligned   =   3
local statusSubjectDetected         =   4
local statusFocusPointsSelected     =   5
local statusNoFocusPointsRecorded   =   6
local statusMfFocusPointsRecorded   =   7
local statusManualFocusUsed         =   8
-- Error codes (there will be only a summary message no details in Focus Information)
local statusError                   =   9
local statusMakerNotesNotFound      =   9
local statusModelNotSupported       =  10
local statusMakerNotSupported       =  11
local statusMissingMetadata         =  12
local statusSevereErrorEncountered  =  13
local status = {

    {  message = "Focus achieved",
       color   = LrColor(0, 0.66, 0),
       tooltip = "Information about AF points recorded as in focus is available and displayed." ,
       link    = "#focus-achieved" },

    {  message = "Focus points outside cropped image area",
       color   = LrColor("orange"),
       tooltip = "One or more active focus points fall partly or entirely outside the visible cropped image area." ,
       link    = "#focus-points-outside-cropped-image-area" },

    {  message = "Focus points may be misaligned due to Transform",
       color   = LrColor("orange"),
       tooltip = "Transform or Upright adjustments may cause focus points and subject-detection frames to appear in the wrong positions." ,
       link    = "#focus-points-may-be-misaligned-due-to-transform-settings" },

    {  message = "Subject detected, but no AF point recorded as in focus",
       color   = LrColor("orange"),
       tooltip = "Subject or face detection information is available and displayed, but no AF point was recorded as in focus." ,
       link    = "#subject-detected-but-focus-not-achieved" },

    {  message = "Focus points selected, but none recorded as in focus",
       color   = LrColor("orange"),
       tooltip = "Information about selected AF points is available and displayed, but no AF point was recorded as in focus." ,
       link    = "#focus-points-selected-but-focus-not-achieved" },

    {  message = "No focus points recorded",
       color   = LrColor("orange"),
       tooltip = "The camera did not record information about selected AF points or AF points in focus." ,
       link    = "#no-focus-points-recorded" },

    {  message = "Focus point recorded in manual focus mode",
       color   = LrColor("orange"),
       tooltip = "A focus area was recorded in manual focus mode. It may have been selected for manual-focus assistance and may not correspond to the area that is actually in focus.",
       link    = "#focus-point-recorded-in-manual-focus-mode" },

    {  message = "Manual focus, no AF points recorded",
       color   = LrColor("orange"),
       tooltip = "The photo was taken in manual focus mode, and the metadata contains no autofocus information.",
       link    = "#manual-focus-no-af-points-recorded" },

    {  message = "Focus info missing from file",
       tooltip = "The photo lacks the camera-specific metadata needed to process and display focus information." ,
       color   = LrColor("red"),
       link    = "#focus-info-missing-from-file" },

    {  message = "Camera model not supported",
       color   = LrColor("red"),
       tooltip = "Focus Points does not currently support this camera model." ,
       link    = "#camera-model-not-supported" },

    {  message = "Camera maker not supported",
       color   = LrColor("red"),
       tooltip = "The camera manufacturer is recognized, but Focus Points does not support its autofocus metadata format.",
       link    = "#camera-maker-not-supported" },

    {  message = "No camera-specific metadata found",
       color   = LrColor("red"),
       tooltip = "The available metadata does not identify the camera make and model.",
       link    = "#no-camera-specific-metadata-found" },

    {  message = "Severe error encountered",
       color   = LrColor("red"),
       tooltip = "An unexpected error occurred while reading, processing, or displaying focus information. Check the log for details." ,
       link    = "#severe-error-encountered" },
}


-- Keywords for retrieving generic items from Lightroom-stored metadata
local metaKeyFileName               = "fileName"
local metaKeyDimensions             = "dimensions"
local metaKeyCroppedDimensions      = "croppedDimensions"
local metaKeyDateTimeOriginal       = "dateTimeOriginal"
local metaKeyCameraMake             = "cameraMake"
local metaKeyCameraModel            = "cameraModel"
local metaKeyLens                   = "lens"
local metaKeyFocalLength            = "focalLength"
local metaKeyFocalLength35mm        = "focalLength35mm"
local metaKeyExposure               = "exposure"
local metaKeyIsoSpeedRating         = "isoSpeedRating"

-- Keywords for retrieving language-dependent items from English EXIF metadata
local metaKeySoftware               = "Software"
local metaKeyCanonSoftware          = "Canon Firmware Version"
local metaKeyExposureBias           = "Exposure Compensation"
local metaKeyExposureProgram        = "Exposure Program"
local metaKeyMeteringMode           = "Metering Mode FP"
local metaKeyExposureTime           = "Exposure Time"
local metaKeyFNumber                = "F Number"

-- @TODO Bring together all the special symbols used by the plugin in one central place!
local utfLinkSymbol = string.char(0xF0, 0x9F, 0x94, 0x97)
local utfEllipsis   = string.char(0xE2, 0x80, 0xA6)

--[[----------------------------------------------------------------------------
  public void
  initialize()

  Reset variables that control certain aspects of the info section generation
------------------------------------------------------------------------------]]
function FocusInfo.initialize()
  FocusInfo.focusPointsInFocus     = false
  FocusInfo.focusPointsSelected    = false
  FocusInfo.focusPointsInvisible   = false
  FocusInfo.focusPointsMisaligned  = false
  FocusInfo.subjectOrFaceDetected  = false
  FocusInfo.severeErrorEncountered = false
  FocusInfo.cropMode               = false
end

--[[----------------------------------------------------------------------------
  private table imageInfo, table shootingInfo, table focusInfo
  getMakerInfo(table photo, table props)

  For each of the three Info view sections collect maker specific information:
  - Specific information on 'Image' and 'Shooting' information will be appended
    to the generic information created in this module
  - 'Focus' information which is maker specific per se

  Returns one view container for each section.
------------------------------------------------------------------------------]]
local function getMakerInfo(photo, props, metadata, funcGetMakerInfo)
  local makerInfo
  if funcGetMakerInfo ~= nil then
    makerInfo = funcGetMakerInfo(photo, props, metadata)
  else
    makerInfo = FocusInfo.emptyRow()
  end
  return makerInfo
end

--[[----------------------------------------------------------------------------
  public table
  emptyRow()

  Returns an "empty row" that is really empty - f:row{} is not
------------------------------------------------------------------------------]]
function FocusInfo.emptyRow()
  return LrView.kIgnoredView
end

--[[----------------------------------------------------------------------------
  public table
  addSpace()

  Returns a spacer to provide extra separation between two rows
------------------------------------------------------------------------------]]
function FocusInfo.addSpace()
  local f = LrView.osFactory()
  return f:spacer{height = 2}
end

--[[----------------------------------------------------------------------------
  public table
  addSeparator()

  Returns a separator line between the current entry and the next one
------------------------------------------------------------------------------]]
function FocusInfo.addSeparator()
  local f = LrView.osFactory()
  return f:separator{ fill_horizontal = 1 }
end

--[[----------------------------------------------------------------------------
  private table row
  addMake(key, value)

  Creates a view container for another row to be added to the current section
------------------------------------------------------------------------------]]
local function addMake(key, value)

  local f = LrView.osFactory()
  local urlMake, tooltip, text_color

  if key and key ~= "" then

    local makerSection = FocusPointPrefs.makerSections[string.lower(DefaultDelegates.cameraMake or "")]
    if makerSection then
      -- camera maker is supported, create link to the User Manual section
      urlMake = FocusPointPrefs.urlUserManual .. makerSection
      tooltip = "Open Camera-maker specific section in User Manual"
      text_color = LrColor(0, 0.25, 1)
    else
      -- camera maker is not supported, create link to the Compatibility section
      urlMake = FocusPointPrefs.urlCompatibility
      tooltip = "Camera-maker not supported. Open Compatibility list"
      text_color = LrColor("red")
    end

    return f:row {
      f:static_text {
        title = key,
        font = "<system>",
        alignment = "left",
        mouse_down = function()
          return true
        end,
        mouse_up = function()
          return true
        end,
      },
      f:spacer { fill_horizontal = 1 },
      f:static_text {
        title = value .. utfLinkSymbol,
        font  = "<system>",
        alignment = "right",
        tooltip = tooltip,
        text_color = text_color,
        immediate = true,
        mouse_down = function()
          LrTasks.startAsyncTask(function()
            LrHttp.openUrlInBrowser(urlMake)
          end)
        end,
      },
    }
  else
    return FocusInfo.emptyRow()
  end
end

--[[----------------------------------------------------------------------------
  public table row
  addRow(key, value)

  Creates a view container for another row to be added to the current section
------------------------------------------------------------------------------]]
function FocusInfo.addRow(key, value)

  local f = LrView.osFactory()
  local keyText, valueText

  -- Construct the right column part, if 'value' is given
  if value ~= nil then
    key = key .. ":"

    -- Truncate value string if it is too long and provide the full text in a tooltip
    local prefs = LrPrefs.prefsForPlugin( nil )
    local tooltip
    if prefs.truncateLongText and Utf8.len(value) > prefs.truncateLimit then
      if string.find(value, "\n") then
        -- do not truncate text that has already been wrapped across multiple lines.
      else
        tooltip = value
        value   = Utf8.sub(value, 1, prefs.truncateLimit-1) .. utfEllipsis
      end
    end

    -- Right column
    valueText = f:column{
      f:static_text{
        title = value,
        tooltip = tooltip,
        font="<system>",
        alignment="right",
        mouse_down = function() return true end,
        mouse_up   = function() return true end,
      },
    }
  end

  -- Left column
  keyText = f:column{
    f:static_text{
    title = key,
      font="<system>",
      alignment="left",
      mouse_down = function() return true end,
      mouse_up   = function() return true end,
    }
  }

  -- Return the row container
  if value ~= nil then
    return f:row {
      keyText,
      f:spacer{ fill_horizontal = 1 },
      valueText
    }
  else
    return f:row {
      keyText
    }
  end
end

--[[----------------------------------------------------------------------------
  public int
  getStatusCode()

  Returns the result of the focus points visualization process as a numeric status code.
------------------------------------------------------------------------------]]
local function getStatusCode()
  local statusCode
  if         FocusInfo.severeErrorEncountered then statusCode = statusSevereErrorEncountered
  elseif     FocusInfo.missingMetadata        then statusCode = statusMissingMetadata
  elseif not FocusInfo.cameraMakerSupported   then statusCode = statusMakerNotSupported
  elseif not FocusInfo.cameraModelSupported   then statusCode = statusModelNotSupported
  elseif not FocusInfo.makerNotesFound        then statusCode = statusMakerNotesNotFound
  elseif     FocusInfo.focusPointsInvisible   then statusCode = statusFocusPointsNotVisible
  elseif     FocusInfo.focusPointsInFocus
         and FocusInfo.manualFocusUsed        then statusCode = statusMfFocusPointsRecorded
  elseif     FocusInfo.focusPointsInFocus
         and FocusInfo.focusPointsMisaligned  then statusCode = statusFocusPointsMisaligned
  elseif     FocusInfo.focusPointsInFocus     then statusCode = statusFocusPointsDetected
  elseif     FocusInfo.manualFocusUsed        then statusCode = statusManualFocusUsed
  elseif     FocusInfo.subjectOrFaceDetected  then statusCode = statusSubjectDetected
  elseif     FocusInfo.focusPointsSelected    then statusCode = statusFocusPointsSelected
  else                                             statusCode = statusNoFocusPointsRecorded
  end
  return statusCode
end

--[[----------------------------------------------------------------------------
  public void
  openHelpOnFocusResults(int statusCode)

  Opens the 'Understanding-Focus-Results' document at the section given by statusCode
------------------------------------------------------------------------------]]
function FocusInfo.openHelpOnFocusResults(statusCode)
  if not statusCode then
    statusCode = getStatusCode()
  end
  LrTasks.startAsyncTask(function()
    LrHttp.openUrlInBrowser(FocusPointPrefs.urlHelpOnFocusResults .. status[statusCode].link)
  end)
end

--[[----------------------------------------------------------------------------
  private table
  statusMessage(int statusCode)

  Returns a view element containing a message stating whether or not focus points
  have been found, and whether or not errors have occurred.
  Error messages will be red, warnings will be orange and success messages will be green.
  The message text will include a clickable link to the relevant section in the
  'Understanding-Focus-Results' document.
------------------------------------------------------------------------------]]
local function statusMessage(statusCode)
  local f = LrView.osFactory()

  if status[statusCode].link == "" then
    -- simple message, no link
    return f:row {
      f:static_text {
        title      = status[statusCode].message,
        text_color = status[statusCode].color,
        tooltip    = status[statusCode].tooltip,
        mouse_down = function() return true end,
        mouse_up   = function() return true end,
      }
    }
  else
    return f:row {
      f:static_text {
        title      = status[statusCode].message,
        text_color = status[statusCode].color,
        tooltip    = status[statusCode].tooltip
                     .. "\nClick " .. utfLinkSymbol .. " to open 'Understanding Focus Results' or press '?'",
        mouse_down = function() return true end,
        mouse_up   = function() return true end,
      },
      f:static_text {
        title = utfLinkSymbol,
        text_color = LrColor(0, 0.25, 1),
        tooltip = "Open 'Understanding Focus Results' (?)",
        immediate = true,
        mouse_down = function()
          FocusInfo.openHelpOnFocusResults(statusCode)
        end,
      },
    }
  end
end

--[[----------------------------------------------------------------------------
  private table
  pluginStatus()

  Returns a view container with specific information if
  - errors or warnings have been encountered
  - a log file has been created using a user-defined level other than 'AUTO' or 'NONE'
  - an update of the plugin is available
------------------------------------------------------------------------------]]
local function pluginStatus()
  local f = LrView.osFactory()
  local prefs = LrPrefs.prefsForPlugin( nil )

  -- Compose update available message, if applicable
  local updateMessage
  if prefs.checkForUpdates and FocusPointPrefs.isUpdateAvailable() then
    updateMessage =
      f:row {
        f:static_text {
          title = "Update available " .. utfLinkSymbol,
          text_color=LrColor("blue"), font="<system>",
          tooltip = "Click to open update release notes",
          immediate = true,
          mouse_down = function()
            LrTasks.startAsyncTask(function()
              LrHttp.openUrlInBrowser( FocusPointPrefs.getReleaseURL() )
            end)
          end,
        },
        f:spacer{fill_horizontal = 1},
        f:push_button {
          title = "Open URL",
          font = "<system>",
          action = function() LrHttp.openUrlInBrowser( FocusPointPrefs.getReleaseURL() ) end,
        },
      }
    else
      updateMessage = FocusInfo.emptyRow()
  end

  -- Compose status message
  local statusMsg
  if Log.errorsEncountered then
    statusMsg = f:static_text {
                  title = "Errors encountered", text_color=LrColor("red"), font="<system>",
                  mouse_down = function() return true end, mouse_up = function() return true end }
  elseif Log.warningsEncountered then
    statusMsg = f:static_text {
                  title = "Warnings encountered", text_color=LrColor("orange"), font="<system>",
                  mouse_down = function() return true end, mouse_up = function() return true end }
  else
    if (prefs.loggingLevel ~= "AUTO") and (prefs.loggingLevel ~= "NONE") and Log.fileExists() then
      -- if user wants an extended log this should be easily accessible
      statusMsg = f:static_text {
                    title = "Logging information collected", font="<system>",
                    mouse_down = function() return true end, mouse_up = function() return true end }
    else
      if prefs.checkForUpdates and FocusPointPrefs.isUpdateAvailable() then
        return
          f:column { fill = 1, spacing = 2,
              f:group_box {title = "Plug-in status:  ", fill = 1, font = "<system/bold>",
                 updateMessage,
              },
          }
      else
        return FocusInfo.emptyRow()
      end
    end
  end

  if prefs.loggingLevel == "NONE" then
    return
      f:column { fill = 1, spacing = 2,
          f:group_box {title = "Plug-in status:  ", fill = 1, font = "<system/bold>",
              f:row {statusMsg},
              f:row{
                f:static_text {title = 'Turn on logging "Auto" for more details', font="<system>",
                               mouse_down = function() return true end, mouse_up = function() return true end }
              },
             updateMessage,
          },
      }
  else
    -- Return the 'status' group element with "check log" button
    return
      f:column { fill = 1, spacing = 2,
          f:group_box {title = "Plug-in status:  ", fill = 1, font = "<system/bold>",
              f:row {
                statusMsg,
                f:spacer{fill_horizontal = 1},
                f:push_button {
                  title = "Check log",
                  tooltip = "Click to open log file (L)",
                  font = "<system>",
                  action = function() Utils.openFileInApp(Log.getLogFileName()) end,
                },
              },
              updateMessage,
          },
      }
  end
end

--[[----------------------------------------------------------------------------
  private table row
  addInfo(string title, string key, table props, table metadata)

  Generate row element to be added to the current view container:
  - Create an entry for 'key' in the property table bound to the dialog view container
  - Compose row, with "[Title]:" on the left, following "props[key]" right aligned
------------------------------------------------------------------------------]]
local function addInfo(title, key, photo, props, metadata)

  -- Helper function to create and populate the property corresponding to metadata key
  local function populateInfo(key, props, metadata)
    local value

    -- Retrieve the value corresponding to 'key'
    if metadata then
      -- 'metadata' has been passed as a parameter -> 'key' refers to an EXIF tag
      if key == metaKeyExposure then
        -- special handling for compound exposure string
        local exposureTime = ExifUtils.findValue(metadata, metaKeyExposureTime)
        local fNumber      = ExifUtils.findValue(metadata, metaKeyFNumber)
        if exposureTime and fNumber then
          value = string.format("%s sec at ƒ / %s", exposureTime, fNumber)
        end
      elseif key == metaKeyExposureBias then
        value = ExifUtils.findValue(metadata, key)
        if value then
          value = value .. " EV"
        end
      elseif key == metaKeySoftware then
        -- Unlike other makers, Canon does not store the firmware version in EXIF 'Software' but in MakerNotes
        value = ExifUtils.findValue(metadata, metaKeyCanonSoftware)
        if value then
          value = value:gsub("^Firmware ", "")
        else
          value = ExifUtils.findValue(metadata, metaKeySoftware)
          if value and (value:match("Adobe") or value:match("DxO")) then
            -- External Software can overwrite the original 'Software' value containing the firmware version
            -- in this case this entry shall not be displayed
            value = nil
          end
        end
      else
        value = ExifUtils.findValue(metadata, key)
      end
    else
      -- 'metadata' has not been passed as a parameter -> 'key' refers to Lightroom metadata
      value = photo:getFormattedMetadata(key)
    end

    -- Populate the property
    if (value ~= nil) then
      props[key] = value
    else
      props[key] = LrStringUtils.trimWhitespace(ExifUtils.metaValueNA)
    end
  end

  -- Populate property with designated value
  populateInfo(key, props, metadata)

  -- Check if there is (meaningful) content to add
  if not props[key] or props[key] == ExifUtils.metaValueNA then
    -- we won't display any "N/A" entries - return empty row
    return FocusInfo.emptyRow()
  end

  if (key == metaKeyFocalLength35mm) and not FocusInfo.cropMode then
    -- we will only display this entry for FF bodies used in DX or APS-C mode
    return FocusInfo.emptyRow()
  end

  if title == "Make" then
    return addMake(title, props[key])
  else
    -- Return the row to be added
    return FocusInfo.addRow(title, props[key])
  end
end

--[[----------------------------------------------------------------------------
  public table
  createInfoView(photo, props)

  Creates the content of information column view container
------------------------------------------------------------------------------]]
function FocusInfo.createInfoView(photo, props, metadata, funcGetImageInfo, funcGetShootingInfo, funcGetFocusInfo)
  local f = LrView.osFactory()

  local makerImageInfo    = getMakerInfo(photo, props, metadata, funcGetImageInfo)
  local makerShootingInfo = getMakerInfo(photo, props, metadata, funcGetShootingInfo)
  local makerFocusInfo    = getMakerInfo(photo, props, metadata, funcGetFocusInfo)

  -- For errors there will be only a summary message, no focus information details
  local statusCode = getStatusCode()
  if statusCode >= statusError then
    makerFocusInfo = f:column {
      fill = 1,
      spacing = 2,
      statusMessage(statusCode),
    }
  else
    makerFocusInfo = f:column {
      fill = 1,
      spacing = 2,
      statusMessage(statusCode),
      makerFocusInfo,
    }
  end

  local infoView = f:column{ fill_vertical = 1,

      f:column { fill = 1, spacing = 2,
          f:group_box { title = "Image Information", fill = 1, font = "<system/bold>",
                        visible = LrView.bind {key = "imageInfoEnabled", object = props},
              f:column {fill = 1, spacing = 2,
                  addInfo("Filename"               , metaKeyFileName           , photo, props),
                  addInfo("Capture Date/Time"      , metaKeyDateTimeOriginal   , photo, props),
                  addInfo("Original Size"          , metaKeyDimensions         , photo, props),
                  addInfo("Current Size"           , metaKeyCroppedDimensions  , photo, props),
                  makerImageInfo
              },
          },
          f:spacer { height = 20 },
          f:group_box { title = "Shooting Information", fill = 1, font = "<system/bold>", visible=false,
                        visible = LrView.bind {key = "shootInfoEnabled", object = props},
              f:column {fill = 1, fill_vertical = 0, spacing = 2,
                  addInfo("Make"                   , metaKeyCameraMake         , photo, props),
                  addInfo("Model"                  , metaKeyCameraModel        , photo, props),
                  addInfo("Software"               , metaKeySoftware           , photo, props, metadata),
                  addInfo("Lens"                   , metaKeyLens               , photo, props),
                  addInfo("Focal Length"           , metaKeyFocalLength        , photo, props),
                  addInfo("FL Equivalent Crop Mode", metaKeyFocalLength35mm    , photo, props),
                  addInfo("Exposure"               , metaKeyExposure           , photo, props, metadata),
                  addInfo("ISO"                    , metaKeyIsoSpeedRating     , photo, props),
                  addInfo("Exposure Bias"          , metaKeyExposureBias       , photo, props, metadata),
                  addInfo("Exposure Program"       , metaKeyExposureProgram    , photo, props, metadata),
                  addInfo("Metering Mode"          , metaKeyMeteringMode       , photo, props, metadata),
                  makerShootingInfo
             },
          },
          f:spacer { height = 20 },
          f:group_box { title = "Focus Information", fill = 1, font = "<system/bold>",
                        visible = LrView.bind {key = "focusInfoEnabled", object = props},
              makerFocusInfo
          },
      },
      f:spacer { height = 20 },
      f:spacer { fill_vertical = 100 },
      pluginStatus(),
  }
  return infoView
end

return FocusInfo
