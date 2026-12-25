# V4 – What's New?

Version 4 is the largest update since the project was revived. It fundamentally changes how Focus Point Viewer integrates with Lightroom.

The most important improvements are:

- **Second Screen mode:** Keep Focus Point Viewer open while continuing to work in Lightroom. Choose between `Interactive` and `Follow Lightroom` behavior, depending on your workflow.
- **Multiple display modes:** Choose between `Direct View`, `Preview Image`, and `Export Image`, each offering different advantages in terms of performance, image quality, and overlay appearance.
- **Improved performance:** Benefit from faster image display and more responsive interaction, particularly when using Direct View.

Together, these changes make Focus Point Viewer considerably more flexible and convenient to use.


### Content
- #### [Second Screen Mode](#1-second-screen-mode)
- #### [Display Modes](#2-display-modes)
- #### [Direct View on Windows](#3-direct-view-on-windows)
- #### [Preview Image and Export Image on macOS](#4-preview-image-and-export-image-on-macos)
- #### [Known Limitations](#5-known-limitations)
- #### [AutoHotkey Companion Script for Windows](#6-autohotkey-companion-script-for-windows)
<br>

### About the limitation references

Some features described in this document rely on Lightroom SDK functionality that behaves differently on Windows and macOS or is currently affected by SDK limitations.

These limitations are indicated by superscript references throughout this document. A complete explanation—including the cause, the impact, possible workarounds, and links to Adobe bug reports—is provided in the [Known Limitations](#5-known-limitations) section.

<br>

## 1. Second Screen Mode

Second Screen mode lets you keep Focus Point Viewer open while continuing to work in Lightroom. Selecting another photo in Lightroom automatically updates the displayed image and its focus point markers without having to close and reopen the plugin.

Previous versions opened the plugin as a modal dialog attached to Lightroom. While the plugin was open, Lightroom could not be used. Second Screen mode removes this limitation by opening Focus Point Viewer in its own independent window that can remain open alongside Lightroom.

Second Screen mode supports two different behaviors:

- **Follow Lightroom** – Focus Point Viewer automatically follows the photo selected in Lightroom, allowing you to continue working in Lightroom while viewing the corresponding photo in Focus Point Viewer.
- **Interactive** – Focus Point Viewer is the primary window for interaction. Keyboard shortcuts operate on the displayed photo, while Lightroom remains accessible for tasks such as selecting photos or changing plugin settings.

### 1.1 Follow Lightroom

This behavior is particularly useful in a **multi-screen setup**.

For example, you can use Lightroom on one screen while displaying Focus Point Viewer on another. The displayed photo automatically updates as you select different photos in Lightroom.

Ideally, Lightroom remains the active application, allowing you to continue navigating and working with your photos without interruption. However, a current Lightroom SDK limitation may cause Focus Point Viewer to take keyboard focus whenever its window opens or refreshes <sup>2</sup>.


**Tip:** This mode is ideal for reviewing large numbers of photos while continuing to work in Lightroom.

<img src="images/SecondScreen%201.jpg" alt="Second Screen 1" style="width: 1000px;"/><br>

### 1.2 Interactive

Second Screen mode is also useful in a **single-monitor setup**.

When reviewing the focus points of multiple photos, you are not restricted to using the Previous and Next keys to navigate between photos. Instead, you can scroll through your Lightroom filmstrip or grid and select the photos you want to inspect. You can also change plugin settings without having to close and reopen Focus Point Viewer.

In this behavior, Focus Point Viewer is the primary window for interaction and receives keyboard input, allowing you to use its keyboard shortcuts while Lightroom remains accessible <sup>2, 3, 4</sup>.

**Tip:** This mode is best suited for keyboard-driven workflows where Focus Point Viewer remains the active window.


<img src="images/SecondScreen%202.jpg" alt="Second Screen 2" style="width: 1000px;"/><br>

### 1.3 Configuration

You can configure Second Screen mode in the `Second Screen` section of the plugin settings, accessible through Lightroom's Plug-in Manager.

The available settings let you:

- Choose whether to use Second Screen mode and, if enabled, select `Follow Lightroom` or `Interactive` behavior.
- Set the fixed aspect ratio reserved for the Photo View.

The window size and display mode are configured separately in the `Display` settings section.

In Second Screen mode, the window maintains a fixed layout when switching between landscape and portrait photos. The Photo View uses the aspect ratio defined in the settings, with images centered within the reserved display area. The Info View remains aligned on the right.

**Note:** The Second Screen window remembers its last position and size. When you change the `Plugin window size` setting, the window content may temporarily occupy less space than the current window size. This can leave additional empty margins on the right or bottom of the window. You can remove these by resizing the window manually once. The adjusted size will be remembered automatically.

**Tip:** When Second Screen mode is disabled, Focus Point Viewer uses the traditional modal dialog behavior. Lightroom cannot be accessed while the plugin is open.

<br>

## 2. Display Modes

*How photos are displayed*

The display mode determines how Focus Point Viewer obtains and displays the photo. The available modes differ in startup speed, image quality, update behavior, and the way markers are displayed.

V4 supports three display modes:

**Direct View** displays the photo directly through Lightroom's internal Develop rendering engine. It overlays the photo with corner markers indicating focus points, detected faces, and detected subjects. Direct View automatically reflects Lightroom edits in real time, effectively mirroring the photo displayed in the Develop module.

**Preview Image** retrieves a preview from Lightroom's preview cache, writes it to a temporary JPEG file, and adds the marker overlays. Because this mode relies on Lightroom's preview cache, performance depends on whether a suitable preview is available and when Lightroom refreshes it.

**Export Image** uses Lightroom's Export feature to save the photo as a JPEG file to disk. Although this is not the fastest mode, it provides reliable results.

The following table summarizes the characteristics of the available display modes:

| Mode                        | Platform | Advantages | Limitations |
|-----------------------------|----------|------------|-------------|
| **Direct&nbsp;View*** | macOS, Windows<sup>5</sup> |  Fastest startup, live updates while editing | In Library, the image may appear after a short rendering delay while Lightroom renders it |
| **Preview&nbsp;Image****    | Windows, macOS<sup>6</sup> |  Usually fast when a Lightroom preview already exists | Performance depends on Lightroom's preview cache |
| **Export&nbsp;Image****     | Windows, macOS<sup>6</sup> | Always produces a reliable image | Typically slower when a Lightroom preview already exists, but often faster when Lightroom first needs to build a preview. |

&nbsp;*&nbsp; Uses corner markers for focus points.<br> 
&nbsp;** Uses full rectangle overlays.<br> 

**Tip:** Each display mode has its strengths. Direct View offers the fastest startup and live updates while editing. Preview Image and Export Image provide full rectangle overlays, which can make focus points, face-detection markers, and subject-detection markers easier to interpret.

**Tip:** There is no single "best" display mode. Depending on your workflow, you may prefer maximum speed, live updates while editing, or the clearer appearance of full rectangle overlays.

### 2.1 Changing the active display mode on the fly

Although Direct View offers the fastest startup, its corner markers can make it difficult to distinguish individual focus points, detected faces, and detected subjects, particularly when a photo contains multiple marked areas. Preview Image and Export Image use full rectangle overlays, which can make the markings easier to interpret.

You can switch between display modes directly from the Focus Point Viewer interface, either by clicking the corresponding control or by using a keyboard shortcut.

Press one of the following keys:

- **D** – Direct View
- **V** – Preview Image
- **E** – Export Image

After you select a different display mode, the window automatically refreshes by closing and reopening.

**Tip:** Switching display modes lets you choose the rendering method that best suits your current task without leaving Focus Point Viewer.

<img src="images/Display%20Modes.jpg" alt="Display Mode Selection" style="width: 1000px;"/><br>

### 2.2 How display modes affect Focus Point Viewer performance

Startup time depends on the camera model, image size, availability of a Lightroom preview, and the selected display mode. The measurements below illustrate the typical differences between the modes.

<img src="images/Time%20to%20Open%20Plugin%20Window.jpg" alt="Time to Open Plugin Window    " style="width: 1000px;"/>


### 2.3 Choosing a display mode

| Your priority | Recommended display mode |
|---------------|--------------------------|
| Fastest startup and live updates while editing | **Direct View** |
| Full rectangle overlays and good performance | **Preview Image** |
| Maximum reliability, regardless of preview availability | **Export Image** |
<br>

## 3. Direct View on Windows

V4 introduces Direct View for Windows users <sup>5</sup>. This display mode has been available on macOS since earlier versions.

Unlike Preview Image and Export Image, Direct View displays Lightroom's rendered photo directly, without creating a temporary JPEG file on disk. This offers two major advantages:

- Significantly faster window opening
- Immediate updates as you edit the photo

**Tip:** Direct View is the recommended choice while editing photos because it provides the fastest startup and reflects Lightroom adjustments immediately.

<br>

## 4. Preview Image and Export Image on macOS

Preview Image and Export Image are not yet available on macOS. Support for both display modes is planned.

**Tip:** These display modes are useful when you prefer full rectangle overlays or require reliable rendering regardless of Lightroom's preview state.
<br>

## 5. Known Limitations

The following limitations affect Focus Point Viewer. Some are caused by current Lightroom Classic SDK behavior and are outside the plugin's control, while others reflect the current state of platform support. As these issues are resolved or support is added, the corresponding limitations will be removed from this section.

Some of these limitations affect the operation of Second Screen mode, particularly on Windows. The optional AutoHotkey companion script provides workarounds for two of these issues. See [AutoHotkey Companion Script for Windows](#6-autohotkey-companion-script-for-windows) for details.

<br>

---
### <sup>1)</sup> Resolved: Focus Point Viewer does not remember its position on a secondary monitor on macOS

**Effect:** In earlier versions of Lightroom Classic, Focus Point Viewer remembered its window position but not the correct screen. When you moved the plugin window to a secondary screen and selected another photo, the window reopened on the primary screen.

**Reason:** Inconsistent behavior of the underlying SDK function for opening floating dialogs on Windows and macOS.

**Status:** Adobe fixed this issue in Lightroom Classic 15.5 (August 2026).

**Bug Report:** [https://community.adobe.com/bug-reports-674/p-mac-sdk-floating-dialog-does-not-reopen-on-second-screen-1628255](https://community.adobe.com/bug-reports-674/p-mac-sdk-floating-dialog-does-not-reopen-on-second-screen-1628255)

<br>

---

### <sup>2)</sup> Focus Point Viewer always becomes the active window when opened

**Effect:** This prevents a smooth Follow Lightroom experience. Whenever Focus Point Viewer opens or refreshes after you select another photo, its window becomes active and receives keyboard input. This interrupts keyboard-driven workflows in Lightroom until you activate Lightroom again.

**Reason:** The Lightroom SDK does not provide a way to specify whether a floating dialog should become active when it is opened.

**Status:** Adobe has acknowledged the issue, and a bug report has been filed.

**Workaround:** On Windows, use the [AutoHotkey Companion Script](#6-autohotkey-companion-script-for-windows).

**How you can help:** If this issue affects your workflow, please consider voting for the Adobe bug report. Adobe uses customer feedback to help prioritize bug fixes, and every vote increases the visibility of the report.

To vote, sign in to the Adobe Community using your Adobe credentials and click the voting button.

**Bug Report:**
[Keyboard input routing of floating dialogs depends on prior SDK calls](https://community.adobe.com/bug-reports-674/p-keyboard-input-routing-of-floating-dialogs-depends-on-prior-sdk-calls-1631366)

<br>

---

### <sup>3)</sup> Resolved: Keyboard shortcuts do not work immediately after opening Focus Point Viewer in Interactive mode on Windows

**Effect:** In Second Screen mode with Interactive behavior, Focus Point Viewer is the active window, but keyboard input is not received until you press Tab, Right Arrow, or Down Arrow, or click a UI control.

**Reason:** Inconsistent behavior of the underlying SDK function on Windows and macOS.

**Status:** Adobe has logged a bug for this issue, and its engineering team is actively working on it.

**Workaround:** On Windows, use the [AutoHotkey Companion Script](#6-autohotkey-companion-script-for-windows).

**How you can help:** If this issue affects your workflow, please consider voting for the Adobe bug report. Adobe uses customer feedback to help prioritize bug fixes, and every vote increases the visibility of the report.

To vote, sign in to the Adobe Community using your Adobe credentials and click the voting button.

**Bug Report:** 
[Floating dialogs are opened without initial keyboard focus](https://community.adobe.com/bug-reports-674/p-floating-dialogs-are-opened-without-initial-keyboard-focus-1631363)

<br>

--- 

### <sup>4)</sup> Focus Point Viewer is always in front in Second Screen mode on Windows    

**Effect:** In Second Screen mode on Windows, the Focus Point Viewer window is always displayed in front of other windows. You cannot bring another application window to the foreground while the plugin window is visible. This limits usability when you want to work with other applications alongside Focus Point Viewer.

**Reason:** Changes Adobe introduced in Lightroom Classic 15.1 affected how floating dialogs are handled. Previously, floating dialogs were always displayed behind other windows. Since these changes, they are always displayed in front.

**Status:** The corresponding [Adobe bug report](https://community.adobe.com/bug-reports-674/p-sdk-floating-dialogs-always-in-back-never-in-front-in-screen-mode-full-screen-on-windows-664457) is still under discussion. The discussion suggests that the always-in-front behavior is limited to the Lightroom screen modes `Normal` and `Full Screen with Menubar`.

**Workaround:** Set Lightroom's screen mode to `Full Screen` and use Focus Point Viewer in `Interactive` mode. This allows you to bring Lightroom to the foreground until you select another photo.

However, this does not allow you to switch freely between Lightroom and other applications. When you switch to another application using Task Manager, the Focus Point Viewer window still covers it.

<br>

--- 

### <sup>5)</sup> Direct View corner markers do not blend seamlessly with the photo on Windows

**Effect:** In Direct View on Windows, the corner markers used for focus points, face detection, and subject detection appear with visible rectangular artifacts around the transparent overlay areas. See the screenshot in [section 2.1](#21-changing-the-active-display-mode-on-the-fly).

**Reason:** The underlying Lightroom SDK handles transparent PNG overlays differently on Windows and macOS when they are used in overlapping layouts.

**Status:** Adobe has acknowledged the issue, and a bug report has been filed.

**Workaround:** Use Preview Image or Export Image instead.

**How you can help:** If this issue affects your workflow, please consider voting for the Adobe bug report. Adobe uses customer feedback to help prioritize bug fixes, and every vote increases the visibility of the report.

To vote, sign in to the Adobe Community using your Adobe credentials and click the voting button.

**Bug Report:** [Windows SDK: Transparent PNG overlays do not composite correctly in overlapping layouts](https://community.adobe.com/bug-reports-674/p-windows-sdk-transparent-png-overlays-do-not-composite-correctly-in-overlapping-layouts-1628087)

<br>

--- 

### <sup>6)</sup> Resolved in PRE M1: Preview Image and Export Image were not available on macOS

**Effect:** macOS users were previously limited to Direct View. While this display mode has many advantages, its corner markers can make it harder to distinguish focus points, face-detection markers, and subject-detection markers, particularly when a photo contains multiple marked areas.

**Resolution:** Starting with PRE M1, all three display modes are available on both Windows and macOS. Preview Image and Export Image use full rectangle overlays, which can make these markers easier to interpret.

<br>



## 6. AutoHotkey Companion Script for Windows

**Windows users:** Focus Point Viewer includes an optional AutoHotkey companion script that works around two Lightroom SDK limitations affecting Second Screen mode.

Limitations 2 and 3 can interfere with the Follow Lightroom and Interactive workflows. To make these modes more convenient to use, the script provides workarounds for both issues.

The script, called `FixSecondScreen`, is included in the plugin installation package. It is provided in both source code and compiled executable formats.

### Installation

The `FixSecondScreen.exe` file is located in the `ahk` folder inside the `focuspoints.lrplugin` folder.

To activate the workaround, create a shortcut to `FixSecondScreen.exe` and place the shortcut in your Windows Startup folder. This ensures that the script starts automatically whenever you start Windows. A green icon in the system tray indicates that the script is running.

### How it works

The script simulates actions that a user would otherwise have to perform manually to work around the Lightroom SDK limitations. It consists of two independent watchers: one for Follow Lightroom and one for Interactive mode.

#### Follow Lightroom: Keeping Lightroom active

While Follow Lightroom is active, the watcher ensures that Lightroom remains the active application so that keyboard navigation continues to work.

As soon as a window with a title beginning with `Focus Points Follow ...` becomes active, the watcher virtually clicks into Lightroom.

**Important:** While this workaround is enabled, you cannot interact reliably with Focus Point Viewer in Follow Lightroom mode. You can click the plugin window and perform an operation, but as soon as the window refreshes, `FixSecondScreen` takes keyboard focus away from the plugin and returns it to Lightroom. Since almost any operation triggers a refresh, this effectively prevents you from continuing to work with the plugin window.

Also, minimizing Lightroom while the Follow Lightroom window is visible immediately restores Lightroom. Minimize or close the Follow Lightroom window first if you want to minimize Lightroom.

#### Interactive: Restoring keyboard focus

While Interactive mode is active, the watcher ensures that the Focus Point Viewer window receives keyboard input.

As soon as a window with a title beginning with `Focus Points Interactive ...` is detected, the watcher activates that window and virtually presses the Down Arrow key. This gives keyboard focus to the keyboard shortcut entry field, allowing keyboard shortcuts to work immediately.

**Note:** The functionality of `FixSecondScreen` could also have been incorporated into the `FocusPointsHotkey` script. However, it has deliberately been kept separate so that users can run either script independently or both together.
