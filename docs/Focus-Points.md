# User Manual

## Content

### [Scope and Limitations](#1-scope-and-limitations)

### [Overview and Basic Operation](#2-overview-and-basic-operation)

*  [Installation](#21-installation)
*  [Focus Point Viewer](#22-focus-point-viewer)<br>
   - [Photo View](#photo-view), [Info View](#info-view), [Navigation Controls](#navigation-controls), [Tagging Controls](#tagging-controls), [Straightening Control](#straightening-control), [Focus Result Messages](#focus-result-messages), [Plugin Status](#plugin-status), [Keyboard Shortcuts](#keyboard-shortcuts) 
*  [Metadata Viewer](#23-metadata-viewer)
*  [Straighten Images](#24-straighten-images)
   - [Operation](#operation), [Customization](#customization), [Keyboard Shortcut](#keyboard-shortcut), [General Remarks](#general-remarks) 
*  [Configuration and Settings](#25-configuration-and-settings)
   - [Display](#251-display), [Second Screen](#252-second-screen), [Marker Appearance](#253-marker-appearance), [User Interface](#254-user-interface), [Straightening](#255-straightening), [Logging](#256-logging), [Updates](#257-updates)
*  [**V4 - What's New?**](V4-New-Features.md) 

### [Display of Focus Points](#3-display-of-focus-points)

* Camera-maker specific sections for:<br> [Canon](#31-canon), [Nikon](#32-nikon), [Sony](#33-sony), [Fujifilm](#34-fujifilm), [Olympus](#35-olympus), [OM System](#36-om-system),  [Panasonic](#37-panasonic), [Leica](#38-leica), [Hasselblad](#39-hasselblad), [Pentax](#310-pentax), [Ricoh](#311-ricoh), [Apple](#312-apple)

### [Status Messages and Warnings](Understanding-Focus-Results.md)

### [Compatibility](Compatibility.md)

* [Cameras that support display of autofocus points](Compatibility.md#cameras-that-support-display-of-autofocus-points)
* [Cameras that support Straighten Images](Compatibility.md#cameras-that-support-straighten-images)
* [Features not supported in earlier versions of Lightroom](Compatibility.md#features-not-supported-in-earlier-versions-of-lightroom)

### [Special Topics](#4-special-topics)

* [How to use a keyboard shortcut to run the plugin](#how-to-use-a-keyboard-shortcut-to-run-the-plugin)
* [How to reduce long wait times when opening the plugin window on Windows](#how-to-reduce-long-wait-times-when-opening-the-plugin-window-on-windows)
* [How to create a debug log file](#how-to-create-a-debug-log-file)

### [Frequently Asked Questions - FAQ](V4-FAQ.md)

### [Glossary](#5-glossary)

### [Video Tutorial](#6-video-tutorial)


<br>

# 1. Scope and Limitations

Focus Points is a plugin for Adobe Lightroom Classic<sup>1</sup> on Windows and macOS. It allows you to:

- See which autofocus point was used when a photograph was taken<sup>2</sup>.
- Review user-selected autofocus points and areas<sup>3,4</sup>.
- Visualize faces and subjects detected by the camera<sup>3,5</sup>.
- Inspect and search image metadata, including camera-specific information.
- Rate, flag, and label photographs directly within the plugin interface<sup>7</sup>.
- Straighten photographs using the camera's recorded roll angle<sup>3,6,7</sup>.

<sup>1</sup> Focus Points is compatible with Lightroom Classic, LR5.7 and LR6 perpetual licenses and LrC subscriptions.<br>
<sup>2</sup> For Canon, Nikon, Sony, Fujifilm, Olympus/OM, Panasonic, Leica, Hasselblad, Pentax, Ricoh, Apple.<br>
&nbsp;&nbsp;&nbsp;Check the [list of supported cameras](Compatibility.md#cameras-that-support-display-of-autofocus-points) to see if your camera is supported.<br>
<sup>3</sup> Depending on the presence of metadata.<br> 
<sup>4</sup> Currently supported for Pentax and OM System.<br> 
<sup>5</sup> Currently supported for Fujifilm, OM System (subjects, faces) and Sony, Olympus, Pentax (faces).<br> 
<sup>6</sup> Currently supported for Canon, Nikon, Fujifilm, Olympus/OM, Panasonic, Leica, Pentax, Ricoh.<br>
<sup>7</sup> Not for LR5.<br>

Feature availability depends on the camera model and the information recorded in the image metadata. Not every camera supports every feature.

For a detailed overview, see the [camera compatibility list](Compatibility.md).

**If you are new to Focus Points, it is recommended that you read chapters 1 and 2, followed by the section in chapter 3 that applies to your camera.**
<br>
<br>

### Focus Points vs. Lightroom Classic

Lightroom Classic now includes a basic display of autofocus points for Canon, Nikon and Sony cameras. However, it displays only a single red focus box and does not provide the detailed visualization and analysis available in Focus Points.

Focus Points supports a much wider range of camera manufacturers. Depending on the camera model and available metadata, it can display active and inactive AF points, user-selected focus areas, and faces and subjects detected by the camera.

In addition, it provides access to camera-specific metadata, focus information and analysis tools, as well as features such as automatic image straightening using recorded roll-angle information.

Focus Points therefore complements Lightroom Classic's built-in functionality by offering a considerably more comprehensive view of how a photograph was captured.


### Principle of Operation

Focus Points uses [ExifTool](https://exiftool.org/) to retrieve metadata directly from image files. Autofocus-related information is extracted and processed to identify and visualize focus points, faces and subjects detected by the camera.

For this to work, the original image file (or a derivative that preserves the relevant metadata) must contain the camera manufacturer's proprietary metadata, commonly referred to as `MakerNotes`. These records contain camera-specific information that is essential for displaying autofocus information.

<u>Note:</u> ExifTool is part of the plugin package and does not need to be installed separately.

Although Focus Points operates within Lightroom Classic, it cannot retrieve camera-specific `MakerNotes` information from the Lightroom catalog. This information is generally not exposed through the Lightroom SDK.

When a photograph is sent to an external editor using Lightroom's `Edit In`command, Lightroom typically creates an intermediate JPEG or TIFF file. Such files generally do not retain the original camera-specific `MakerNotes` required for autofocus analysis.

Consequently, photographs returned from external editors may no longer contain the information needed to display focus points.

**Examples of situations in which focus point information is unavailable:**
- Photo edited in Photoshop and returned as a PSD or TIFF file
- Photo sent to a third-party editor using Lightroom's `Photo → Edit In` command and returned to Lightroom as a TIFF file, e.g., Topaz, Nik, or Photomatix.
- DNG files created by Lightroom's Photo Merge (HDR or Panorama)
- Photos exported to disk and subsequently re-imported into Lightroom
- A Smart Preview when the original image file is unavailable 

External applications launched from Lightroom that use the original RAW file as input (typically through the `Plug-in Extras` menu) may preserve the information required by Focus Points.

In this case, Lightroom passes the image file's path to the external application rather than creating and passing a new image file. If the application leaves the original `MakerNotes` intact, Focus Points can still access the required information.

<span id="supported-dng-files"></span>
**Examples of DNG files that may retain the required camera metadata:**

- DNG files converted from RAW using Adobe's DNG Converter, either as a standalone application or from within Lightroom.
- DNG files created by DxO PhotoLab, Luminar Neo, Topaz Photo AI
- DNG files created by Lightroom's Enhance feature, e.g. AI Denoise (prior to LrC 14.4)

Whether autofocus information is available depends on the camera model and the metadata preserved during conversion. For example, focus point information is not available in Fujifilm DNG files.

**Situations where focus point information may be misleading:**

* [Focus and Recompose](Understanding-Focus-Results.md#focus-and-recompose)<br>When you focus on your subject and then recompose by moving the camera, the recorded focus point generally reflects its original position when focus was acquired. It does not move with the subject during recomposition. 
* [Back-Button Focus](Understanding-Focus-Results.md#back-button-focus-bbf)<br>This is similar to Focus and Recompose because the underlying principle is the same. 

<br>

# 2. Overview and Basic Operation
This section will explain how to install, configure, and use the plugin.


## 2.1 Installation

### Quick Installation

1. Download the latest [Focus Points release](https://github.com/FocusPointsLrC/Focus-Points/releases/latest).

2. Extract the downloaded ZIP file. You will find a folder named `focuspoints.lrplugin`.

3. **New installation:** Move the `focuspoints.lrplugin` folder to a location of your choice.

   To **update an existing installation**:
   - Close Lightroom Classic.
   - Remove or rename the existing `focuspoints.lrplugin` folder.
   - Move the new `focuspoints.lrplugin` folder to the same location.

4. Open Lightroom Classic and select `File → Plug-in Manager`.

5. Click `Add`, browse to the `focuspoints.lrplugin` folder and select it.<br>On Windows, click `Select Folder`; on macOS, click `Add Plug-in`.



### Detailed Instructions

1. Download the [latest release](https://github.com/FocusPointsLrC/Focus-Points/releases/latest) of the plugin package.<br>
A file named `Focus-Points-[plugin_version].zip` will be downloaded to your computer.


2. Unzip the downloaded file. Inside the extracted content locate the plugin folder `focuspoints.lrplugin`.<br>
On macOS, the ZIP file is usually extracted automatically, depending on your system settings.


3. Find the folder where you want to keep your Lightroom plugins.<br>
If you don't already have a dedicated folder for your plugins, you can use Lightroom Classic's default plug-in location:

   1. Open Lightroom Classic and go to `File → Plug-in Manager`.
   2. Click `Add`.

   The folder-selection dialog opens at Lightroom Classic's default plug-in location. You can use this location or navigate to another folder of your choice.<br>
   You can also create a separate folder for your Lightroom plugins, for example, `Documents\Lightroom Plugins` (Windows) or a folder in your user account on macOS.


4. To **update an existing installation**, first remove or rename the folder containing the previous version of Focus Points. This must be done at the operating system level. Removing a plugin from Lightroom's Plug-in Manager only removes it from Lightroom's list of installed plugins. The actual plugin files remain on disk.<br>
 Renaming the folder rather than deleting it allows you to revert to the previous version if the update causes problems.<br>
**Important:** Copying the downloaded files over those in the existing folder is not recommended!

5. Move the downloaded plugin folder `focuspoints.lrplugin` to the folder where you keep your Lightroom plugins.<br> 

6. Open Lightroom Classic and select `File → Plug-in Manager`.<br>
**New installation:**<br>
_Windows_: Click the `Add` button and select the plugin.<br>
_macOS_: If you copied the plugin to Lightroom Classic's default plug-in location, it should already be listed. Simply activate it. Otherwise, click `Add` and select the plugin.<br>
**Updating an existing installation:**<br>
If Lightroom Classic was left running while the plugin files were replaced, select Focus Points in Plug-in Manager and click `Reload Plug-in`.

Before using the plugin for the first time, it is recommended that you review the settings and configure the plugin to suit your needs. See the [Quick Setup Guide](V4-Quick-Setup-Guide.md) for instructions on the essential settings, including how to set up a keyboard shortcut to run the plugin.


**Tip:**
If you have never used Lightroom plugins before and are looking for some basic information, a video tutorial would be a good place to start. For example, [How to Install & Remove Lightroom Plug-ins (11:30)](https://www.youtube.com/watch?v=DFFA8nKBsJw). 


<br>

## 2.2 Focus Point Viewer
Once the plugin has been installed and configured, choose one or more photos and either use the keyboard shortcut or select the appropriate command:

`File → Plug-in Extras → Show Focus Point`

### User Interface

The Focus Point Viewer window is divided into three main areas:

- **Photo View (1)** on the left displays the photo with visualized autofocus points, detected faces and subjects, and other relevant information.
- **Info View (2+3)** on the right displays image, shooting and focus information that can help you evaluate the photo and its focus results.
- **Control Bar (4+5+6)** at the bottom provides controls for navigating between photos, tagging them, and straightening them.

<a href="images/User Interface.jpg" target="_blank">
  <img src="images/User Interface.jpg" alt="User Interface" style="width: 1000px;"/>
</a>

The window cannot be resized by dragging its edges. However, you can change its size with the [Size of plugin window](#size-of-plugin-window) setting or the `<` and `>` keyboard shortcuts. 

For more detailed information, see the following sections (numbering according to labeling of elements):

1. [Photo View](#photo-view)
2. [Info View](#info-view) with [Focus Result Message](#focus-result-messages)
3. [Plugin Status](#plugin-status)
4. [Navigation Controls](#navigation-controls)
5. [Tagging Controls](#tagging-controls)
6.  [Straightening Control](#straightening-control)
7. [Keyboard Shortcuts](#keyboard-shortcuts)
8. [Check the FAQ](#got-a-question-check-the-faq) 


### Photo View

The plugin uses markers to visualize autofocus (AF) points, detected faces and subjects, and the camera's crop area. The markers are displayed over the photo and differ in color and appearance depending on the type of information they represent.

<a href="images/Basic Operation 1.jpg" target="_blank">
  <img src="images/Basic Operation 1.jpg" alt="Basic Operation 1" style="width: 1000px;"/>
</a>

The table below summarizes the different types of information the plugin can display and the corresponding marker colors and appearance. On Windows, markers are displayed as solid frames; on macOS, they are displayed using corner markers*.

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
| <img src="images/af_infocusdot.png" alt="infocusdot" style="width: 20px;"/>  | <img src="images/af_infocusdot_win.png" alt="infocusdot" style="width: 20px;"/> |    red     | Active AF point represented by the pixel coordinates reported by the camera |
|   <img src="images/af_selected.png" alt="selected" style="width: 29px;"/>    |   <img src="images/af_selected_win.png" alt="selected" style="width: 29px;"/>   |   white    | User-selected AF point                                                                   |
|   <img src="images/af_inactive.png" alt="inactive" style="width: 20px;"/>    |   <img src="images/af_inactive_win.png" alt="inactive" style="width: 20px;"/>   |   gray     | Inactive AF point — part of the DSLR AF point array, but not used to focus the image     |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or subject detected by the camera                                                   |
|       <img src="images/af_crop.png" alt="crop" style="width: 20px;"/>        |       <img src="images/af_crop_win.png" alt="crop" style="width: 20px;"/>       |   black    | Area of the image used by the camera in crop mode                                        |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>

\* *Technical note:* Windows and macOS use different methods to render overlays, which is why the display of focus points and other elements differs between the two platforms. On macOS, markers for focus points, face and subject detection, and crop areas are displayed using corner markers. On Windows, all markers are displayed as solid frames.

This difference is due to limitations of the Lightroom SDK: its overlay methods work on macOS but not on Windows. On Windows, the plugin uses ImageMagick (`mogrify`) to draw the markers.

Providing the same rendering method on both platforms, ideally with a user-selectable option, is planned for V4. However, this depends on an Adobe fix and on finding a practical way to integrate ImageMagick into the macOS version. Both aspects are still being investigated. 


### Info View

The Info View to the right of the Photo View is divided into three sections:

- Image Information
- Shooting Information
- Focus Information

Image Information and Shooting Information are largely based on data from the Lightroom catalog and are therefore generally available for every photo. Depending on the information available in the camera's `MakerNotes`, these sections may also include various camera-specific details, such as crop mode, drive mode, shot number, etc. This information can be useful when evaluating focus results.

Focus Information is only available if the original image file contains the metadata required by the plugin. See [Scope and Limitations](#1-scope-and-limitations) for more details.


#### Focus Distance, Depth of Field, Hyperfocal Distance

Most camera makers include subject or focus distance information in their `MakerNotes`. Sony, Fujifilm, and Pentax do not, so this section is not relevant for photos taken with their cameras.

ExifTool uses the focus distance information to calculate the depth of field (DoF). This can help you assess whether the lens was stopped down sufficiently to keep the desired portion of the subject within the zone of acceptable sharpness.

ExifTool also calculates the hyperfocal distance. This can help you determine whether the autofocus was set to the appropriate distance for photos that should be sharp from front to back, such as landscapes.

Note that focus distance values are not highly accurate. Cameras are not designed to measure distances. The values recorded in the EXIF data are byproducts of the focusing process, derived from control information used to move the lens to a certain distance. The number of focus steps can be translated into an approximate distance, but the accuracy—and therefore the usefulness—of this information depends on several factors.

Typically, focus distance values are less accurate at short focal lengths. They are also likely to be inaccurate under extreme conditions, such as macro photography or focusing at infinity. The equipment itself also plays a role.

**Technical note:** ExifTool creates the pseudo tags `DepthOfField` and `HyperfocalDistance`, which can be seen in the ExifTool output. For its DoF calculation, it uses the standard circle of confusion (CoC) value for the respective sensor. This value is based on conventional viewing conditions and represents a threshold for what is considered acceptably sharp. However, perceived sharpness also depends on how an image is viewed. Viewing an image at a larger size, from a closer distance, or at high magnification on a high-resolution display can reveal details and blur that would otherwise go unnoticed. Under these conditions, a smaller CoC would be required, resulting in a narrower depth of field.

<a href="images/Basic Operation 5.jpg" target="_blank">
  <img src="images/Basic Operation 5.jpg" alt="Basic Operation 5" style="width: 750px;"/>
</a>

Example: The DoF in this photo is only about 2 cm. At the selected aperture of f/1.8, the eyes will therefore be outside the zone of sharpness if focus is set on the front whiskers.


### Focus Result Messages

The first line in the `Focus Information` section displays a **Focus Result Message**. It summarizes the focus information recorded by the camera and indicates whether focus was successfully achieved. The message is color-coded according to its type: green for success, orange for warnings, and red for errors.


| Focus Result Message | Type | Meaning |
|---|:-:|---|
| [Focus achieved](Understanding-Focus-Results.md#focus-achieved) | Success | The camera recorded one or more active AF points. |
| [Focus points outside cropped image area](Understanding-Focus-Results.md#focus-points-outside-cropped-image-area) | Warning | One or more active AF points are partially or completely outside the visible cropped image area. |
| [Focus points may be misaligned due to Transform](Understanding-Focus-Results.md#focus-points-may-be-misaligned-due-to-transform-settings) | Warning | Transform or Upright operations may have changed the image geometry, causing focus points and subject-detection frames to be displayed in incorrect positions. |
| [Subject detected, but no AF point recorded as in focus](Understanding-Focus-Results.md#subject-detected-but-focus-not-achieved) | Warning | The camera recorded subject or face detection information, but did not record any AF point as being in focus. |
| [Focus points selected, but none recorded as in focus](Understanding-Focus-Results.md#focus-points-selected-but-focus-not-achieved) | Warning | One or more AF points were selected, but the camera did not record any AF point as being in focus. |
| [No focus points recorded](Understanding-Focus-Results.md#no-focus-points-recorded) | Warning | The camera did not record information about selected AF points or AF points in focus. This often indicates that focus was not achieved. |
| [Focus point recorded in manual focus mode](Understanding-Focus-Results.md#focus-point-recorded-in-manual-focus-mode) | Warning | The camera recorded a focus area even though the photo was taken in manual focus mode. This may simply be an area selected for manual-focus assistance, not necessarily the area where the photographer actually focused. |
| [Manual focus, no AF points recorded](Understanding-Focus-Results.md#manual-focus-no-af-points-recorded) | Warning | The photo was taken in manual focus mode, and no autofocus information is available in the metadata. |
| [Focus info missing from file](Understanding-Focus-Results.md#focus-info-missing-from-file) | Error | The original camera-specific metadata required to process and display focus information is missing from the file. |
| [Camera model not supported](Understanding-Focus-Results.md#camera-model-not-supported) | Error | The camera model is not supported by the plugin. |
| [Camera maker not supported](Understanding-Focus-Results.md#camera-maker-not-supported) | Error | The camera manufacturer is known, but its AF metadata format is not supported by the plugin. |
| [No camera-specific metadata found](Understanding-Focus-Results.md#no-camera-specific-metadata-found) | Error | The camera make and model cannot be identified from the available metadata. |
| [Severe error encountered](Understanding-Focus-Results.md#severe-error-encountered) | Error | An unexpected error occurred while reading, processing, or displaying focus information. |


Each message in the table links to a detailed explanation of what it means and, where applicable, how to deal with the warning or error.

You can also open the explanation for the current photo directly from the plugin window by clicking the link icon 🔗 next to the Focus Result Message:

<a href="images/Basic Operation 6.jpg" target="_blank">
  <img src="images/Basic Operation 6.jpg" alt="Basic Operation 6" style="width: 1000px;"/>
</a>

### Plugin Status

If warnings or errors occur while processing the autofocus metadata, a status message is displayed at the bottom of the Info View. Click the `Check log` button to open the log file for more details. The log contains information about the metadata processing, including which tags were found or missing.

See [Logging](#256-logging) for information on how to configure logging.

For the example above, where the Focus Result Message is "Focus info missing from file," the log file contains the following entries:

<a href="images/Basic Operation 3.jpg" target="_blank">
  <img src="images/Basic Operation 3.jpg" alt="Basic Operation 3" style="width: 1000px;"/>
</a>

There are two warnings and one error:  
The `CameraSettingsVersion` tag was not found, indicating that the file does not contain a `MakerNotes` section with the AF information required by the plugin. The image was not created by a camera but by an application. In this example, it is a JPEG file exported from Lightroom.


### Navigation Controls

Use the `Next image` and `Previous image` buttons to navigate between photos.

When only one photo is selected in Lightroom, the buttons navigate through the filmstrip. Navigation stops at the beginning or end of the filmstrip; there is no wrap-around.

When multiple photos are selected in Lightroom before opening the plugin, navigation is restricted to those selected photos. In this case, moving past the last photo in the selection takes you back to the first, and moving backward from the first photo takes you to the last.

**Note:** Navigation through the filmstrip when only one photo is selected uses the `LrSelection` namespace, which is only available in SDK version 6.0 and later. Therefore, this feature is not available in LR5.7. In LR5.7, you can navigate only through a selection of multiple photos.

### Tagging Controls

The plugin provides controls for flagging, rating, and assigning color labels to photos directly from its interface. These controls are particularly useful when selecting photos based on focus accuracy.

<img src="images/Settings - TaggingControlsWIN.jpg" alt="Settings - TaggingControlsWIN" style="width: 850px;"/> Windows

<img src="images/Settings - TaggingControlsMAC.jpg" alt="Settings - TaggingControlsMAC.jpg" style="width: 850px;"/> macOS

The controls work in the same way as their Lightroom counterparts and support the same [keyboard shortcuts](#keyboard-shortcuts). Using a shortcut with `Shift` also advances the plugin to the next photo.

**Notes and Restrictions:**

- Although the plugin allows you to change a photo's flag status, rating, and color label, the tagging controls themselves are not updated to reflect these changes. Lightroom acknowledges each change immediately with a standard message, and the updated status is reflected in the filmstrip for the selected photo. **It is recommended that you adjust the sizes of the plugin window and Lightroom's filmstrip so that both are visible at the same time when using these controls.**

- Using the `Shift` + `0`–`9` keyboard shortcuts requires the plugin to know which international keyboard layout is currently in use. This is necessary because the plugin cannot recognize key codes; it can only work with text input. See [Keyboard Shortcuts](#keyboard-shortcuts).

  You can configure the keyboard layout in the plugin settings, under the `User Interface` section, using the [Keyboard Layout](#keyboard-layout) setting.

- The Lightroom SDK does not support clickable images, so all control elements must be implemented as text or text buttons. Because the plugin UI renders Unicode star characters as small, barely recognizable symbols, the rating controls are represented by numbers 1–5 instead.

- You can hide the tagging controls and disable the related keyboard shortcuts in the plugin settings, under the `User Interface` section.

- **Note:** The tagging features use the `LrSelection` namespace, which is only available in SDK version 6.0 and later. Therefore, these features are not available in LR5.7.


### Straightening Control

You can straighten the photo currently displayed in the Focus Point Viewer and immediately review the result. If necessary, you can restore the previous crop settings using the `Reset` button. This control is the interactive counterpart to the batch [Straighten Images](#24-straighten-images) function. The same options and restrictions apply.


**How the Straighten Control Works**

1. Two angle values are relevant when straightening a photo:
   - **Roll Angle** – the horizontal tilt of the camera when the photo was taken.
   - **Crop Angle** – the rotation angle currently applied to the photo in Lightroom.

2. Both angles are measured in degrees. A negative value indicates rotation to the left, while a positive value indicates rotation to the right.

3. A photo is considered level when its Roll Angle is zero. If the Roll Angle is not zero, the photo needs to be rotated by the opposite angle to compensate for the camera's tilt.

4. When the Roll Angle and Crop Angle do not balance each other, their values are displayed in red. In this state, clicking `Straighten` first resets the existing Crop Angle and then applies a rotation equal to the negative Roll Angle. This corrects the camera's tilt, regardless of the Crop Angle previously applied in Lightroom.

5. When the Roll Angle and Crop Angle balance each other—that is, their values cancel each other out—they are displayed in green. In this state, the `Straighten` button changes to `Reset`. Clicking `Reset` restores the crop settings that were in effect before the photo was straightened.

**Example: Straightening a photo that was not taken level**

When you open a photo in the Focus Point Viewer, red text in the `Straighten` control indicates that the Roll Angle and Crop Angle are not balanced. The camera's tilt has therefore not been fully compensated. You can click `Straighten` to correct the tilt:

<a href="images/Straighten Control 1.jpg" target="_blank">
  <img src="images/Straighten Control 1.jpg" alt="Straighten Control 1" style="width: 1000px;"/>
</a>

The result is displayed in a refreshed window. The text is now green, indicating that the Roll Angle and Crop Angle are balanced. The photo is now level:

<a href="images/Straighten Control 2.jpg" target="_blank">
  <img src="images/Straighten Control 2.jpg" alt="Straighten Control 2" style="width: 1000px;"/>
</a>

If the result is not satisfactory, click `Reset` to restore the crop settings that were in effect before straightening.

The edits made by the straightening operation are recorded in Lightroom's History panel:

<img src="images/Straighten Control 3.jpg" alt="Straighten Control 3" style="width: 600px;"/><br><br>

**Example: Straightening a photo with the `Upright Level` setting already applied**

Lightroom provides several options for straightening a photo. The `Upright Level` option automatically corrects horizontal tilt. It can be applied individually or during import.

While this works quite well for photos with clear horizontal reference lines, it can produce unexpected results when such references are missing or misleading.

In this example, `Upright Level` was applied to a photo of a bird on a pole:

<a href="images/Straighten Control 4.jpg" target="_blank">
  <img src="images/Straighten Control 4.jpg" alt="Straighten Control 4" style="width: 1000px;"/>
</a>

The text `Transform` next to the `Crop` angle indicates that Transform settings have been applied to this photo. These settings can result from one of the six Upright tools or from any of the individual Transform controls shown below:

<img src="images/Straighten Control 9.jpg" alt="Straighten Control 9"/>

The result of `Upright Level` is clearly not satisfactory. The tool used the fence wire as a reference, even though it is not a suitable horizontal reference.

Can the Focus Point Viewer's Straighten control do a better job?

<a href="images/Straighten Control 5.jpg" target="_blank">
  <img src="images/Straighten Control 5.jpg" alt="Straighten Control 5" style="width: 1000px;"/>
</a>

After you click `Straighten`, a warning appears asking you to confirm whether you want to overwrite the existing Transform settings. These settings are not permanently deleted; you can restore them using the `Reset` button if necessary.

<a href="images/Straighten Control 6.jpg" target="_blank">
  <img src="images/Straighten Control 6.jpg" alt="Straighten Control 6" style="width: 1000px;"/>
</a>

Applying the Roll Angle compensation produces a much better result than Lightroom's Upright tool.  

The History panel shows the individual steps taken during straightening and allows you to undo the changes by selecting `Reset`.

<img src="images/Straighten Control 7.jpg" alt="Straighten Control 7"/><br><br>

**Example: Roll Angle information is not available in the metadata**

If a photo cannot be straightened because Roll Angle information is unavailable, the text is displayed in black and the control is disabled. Hovering over the text displays a tooltip explaining the reason, such as an unsupported camera model or missing Roll Angle information.

<a href="images/Straighten Control 8.jpg" target="_blank">
  <img src="images/Straighten Control 8.jpg" alt="Straighten Control 8" style="width: 1000px;"/>
</a>
<br><br>


### Keyboard Shortcuts

Keyboard shortcuts allow you to navigate between photos and perform the actions available in the Focus Point Viewer without using the mouse. The following table lists all available shortcuts.

| Action                                      | Keyboard shortcuts |
|---------------------------------------------|--------------------|
| **Navigation**                              | &nbsp;             | 
| Previous image                              | `-`                |
| Next image                                  | `+`, `Spacebar`    |
| **Flagging**                                | &nbsp;             |
| Mark photo as a Pick                        | `P`                |
| Mark photo as a Pick and go to next photo   | `Shift`+`P`        |
| Mark photo as a Reject                      | `X`                |
| Mark photo as a Reject and go to next photo | `Shift`+`X`        |
| Remove flag                                 | `U`                |
| Remove flag and go to next photo            | `Shift`+`U`        |
| **Rating**                                  | &nbsp;             |
| Set rating                                  | `1`-`5`            |
| Set rating and go to next photo             | `Shift`+`1`-`5`    |
| **Color**                                   | &nbsp;             |
| Assign red color label                      | `6`                |
| Assign yellow color label                   | `7`                |
| Assign green color label                    | `8`                |
| Assign blue color label                     | `9`                |
| Assign color label and go to next photo     | `Shift`+`6`-`9`    |
| **Straighten**                              | &nbsp;             |
| Straighten current photo                    | `S`                |
| Reset crop (undo straightening)             | `R`                |
| **Screen Modes (V4 only)**                  | &nbsp;             |
| Direct View                                 | `D`                |
| Preview Image                               | `V`                |
| Export Image                                | `E`                | 
| **Miscellaneous**                           | &nbsp;             |
| Decrease plugin window size                 | `<`                |
| Increase plugin window size                 | `>`                |
| Open User Manual                            | `M`                |
| Open Frequently Asked Questions (FAQ)       | `H`                |
| Understanding Focus Results                 | `?`, `F`           |
| Check Log                                   | `L`                |
| Close                                       | `C`                |

#### Important Technical Note on Keyboard Shortcuts

The Lightroom SDK does not support native handling of keyboard events in plugin dialogs. To work around this limitation, the plugin captures keyboard shortcuts through a designated text input field. This approach has some limitations, which are explained below.

The plugin can only process text input; it cannot recognize key codes. When you press a keyboard shortcut, such as `P` to set a photo as a Pick or `+` to navigate to the next image, the character is entered into the designated input field. If it matches a defined shortcut, the corresponding action is performed.

**Arrow keys, function keys, `Esc`, `Return`, and similar keys do not produce text input.** Consequently, shortcuts are limited to printable ASCII characters.

This approach works as long as the input field retains keyboard focus.

**Windows:** Keyboard focus is lost when you press `Tab` or click the photo. Clicking other controls does not remove focus, so you can continue using keyboard shortcuts while operating the plugin with the mouse.

**macOS:** Clicking any control, such as a button, link, or tagging icon, removes focus from the input field. Since the interface contains many different controls, it can be difficult to combine mouse operation and keyboard shortcuts when working on the same photo.

By default, the input field is visible to indicate when it has lost focus. To resume using keyboard shortcuts, click the field again.

You can customize the appearance and size of the input field in the [plugin settings](#text-input-field-for-keyboard-shortcuts).


### Got a question? Check the FAQ!

If you have a question or encounter an issue while working with Focus Point Viewer, you can access the [Frequently Asked Questions (FAQs)](V4-FAQ.md) to find an answer with a single click.

### Buy me a coffee
Several of you have asked how you can show your appreciation for the work I have done to significantly improve the plugin over the past year. 

If you would like to show your appreciation, you can now support the project via [Ko-fi](https://ko-fi.com/focuspoints)*. Simply click the link next to the coffee cup.

*Ko-fi is a well-established service that enables users to support creators through voluntary donations.
Payments are processed securely via PayPal or credit/debit card, and no account or subscription is required.

<br>                               

## 2.3 Metadata Viewer

The Metadata Viewer allows you to explore the metadata recorded in an image file. It provides access to a much wider range of information than is available in Lightroom or the Focus Point Viewer, including all metadata tags that ExifTool can extract.

`File → Plug-in Extras → Show Metadata`

The metadata list can be filtered by group, tag name (key), or value. The filters support pattern matching using the following special characters:

| Character | Meaning |
|:---------:|---------|
| `.` | Any character |
| `+` | One or more repetitions of the preceding character |
| `*` | Zero or more repetitions of the preceding character |
| `^` | Start of string |
| `$` | End of string |


**Note:** The plugin uses Lua's `string.find()` function to filter metadata. This function supports Lua patterns, which offer more advanced pattern matching than the special characters listed above. For details, see the [Lua documentation on patterns](https://www.lua.org/pil/20.2.html). However, the basic patterns described here should be sufficient for most metadata searches.

Clicking the `Open as text` button opens the full metadata output in your default text editor.

**Technical note:** The metadata displayed in the viewer corresponds to the output of `exiftool -a -u -sort <file>`. The options tell ExifTool to include duplicate and unknown tags and sort the output.

**Example** 

Let's look at an example using a photo of a White-tailed Eagle:

<a href="images/Metadata 1.jpg" target="_blank">
  <img src="images/Metadata 1.jpg" alt="Metadata 1" style="width: 1000px;"/>
</a>

I still remember that the eagle was quite close when I took this shot and wasn't flying very high. But I wanted to find out how far above me it was:

My OM-1 camera records the roll and pitch angles, which describe the camera's tilt in the horizontal and vertical planes. In this case, we're interested in the pitch angle.

We could scroll through the entire metadata list and look for the relevant tag:

<img src="images/Metadata 2.jpg" alt="Metadata 2"/>

Or we could filter the list to show only tags containing the word `angle`:

<img src="images/Metadata 3.jpg" alt="Metadata 3"/>

The pitch angle is 4.1°. Assuming a distance of approximately 50 m, the height difference is about 50 m × sin(4.1°) ≈ 3.60 m. Quite close for such a majestic bird!


<br>

## 2.4 Straighten Images

To straighten a selection of photos in batch mode, choose:
 
`File → Plug-in Extras → Straighten Images`

The function reads the camera's roll angle from the metadata of each selected photo and applies the corresponding crop rotation to compensate for the camera's tilt.

While manually straightening individual photos is straightforward, and Lightroom also offers automatic straightening through the `Upright` options in its `Transform` panel, Straighten Images is particularly useful for correcting a series of photos taken in burst mode, such as wildlife, sports, or action shots. It is especially helpful when a scene lacks clear horizontal or vertical reference lines that you—or Lightroom's `Upright` tool—could use to straighten the image.

Since the function relies on the `RollAngle` metadata tag, it is supported only by [certain cameras that record this information](Compatibility.md#cameras-that-support-straighten-images).

**Note:** Straighten Images is not available in LR5 because Lightroom SDK version 5.x does not support the required functionality.


**Example**

The photo has a roll angle of 2.5°. Applying a crop angle of −2.5° compensates for the camera's tilt. As rotating the photo changes its boundaries, Lightroom adjusts the crop to remove the empty areas at the corners.

The screenshot below shows the result in Lightroom's `Crop & Straighten` tool. The original image boundaries are visible alongside the straightened crop.

Using Straighten Images produces the same result as manually entering the roll angle compensation in Lightroom. You can then modify the crop angle or revert the correction as desired.

<a href="images/Straighten Images 1.jpg" target="_blank">
  <img src="images/Straighten Images 1.jpg" alt="Straighten Images 1" style="width: 1000px;"/>
</a>

### Operation

After selecting the photos, choose `Straighten Images` from the `Plug-in Extras` menu.

The plugin processes the selected photos one by one. For each photo, it retrieves the `RollAngle` value from the metadata, if available, and applies the corresponding correction by adjusting the crop angle.

Lightroom's standard progress bar in the top-left corner shows the progress of the operation. You can interrupt the process by clicking the `x` icon next to the progress bar.

<a href="images/Straighten Images 2.jpg" target="_blank">
  <img src="images/Straighten Images 2.jpg" alt="Straighten Images 2" style="width: 1000px;"/>
</a>


By default, a brief pop-up notification confirms successful completion of the process.

<a href="images/Straighten Images 3.jpg" target="_blank">
  <img src="images/Straighten Images 3.jpg" alt="Straighten Images 3" style="width: 1000px;"/>
</a>

If any photos cannot be processed, or if warnings or errors occur, a dialog displays a summary of the results. Photos may be skipped when existing crop or Transform settings are protected from overwriting, or when the required correction falls outside the configured angle limits. You can configure the conditions under which this dialog appears.

<a href="images/Straighten Images 4.jpg" target="_blank">
  <img src="images/Straighten Images 4.jpg" alt="Straighten Images 4" style="width: 1000px;"/>
</a>

For more detailed information, click `See details` to open the log file:

<a href="images/Straighten Images 5.jpg" target="_blank">
  <img src="images/Straighten Images 5.jpg" alt="Straighten Images 5" style="width: 1000px;"/>
</a>


### Customization

The following options let you control how Straighten Images handles existing crop and Transform settings and define the range of roll angles for which corrections are applied.

<img src="images/Straighten Images 6.jpg" alt="Straighten Images 6"/>

For a detailed explanation of these settings, see [Straightening](#255-straightening)


### Keyboard Shortcut

The FocusPointsHotkey scripts and their precompiled executables also support the `Ctrl + Numpad -` shortcut for running Straighten Images.

### General Remarks

The quality of the straightening result depends primarily on two factors:

- The accuracy of the camera's roll angle measurement
- The accuracy of the camera's level gauge calibration

Straightening photos of man-made structures can be less straightforward. In these cases, precise leveling is often important, and correcting horizontal tilt alone may not be sufficient. Vertical perspective distortion may also need to be corrected.

By contrast, Straighten Images is particularly useful for nature, wildlife, sports, and action photography. In these genres, photos often lack clear horizontal or vertical reference lines that could be used for manual straightening. The feature is also useful for burst sequences, such as photographing birds in flight, when tracking a moving subject can easily cause the camera to tilt.

The plugin can often produce more reliable results when correcting horizontal tilt than Lightroom's `Upright Level` tool because it uses the camera's recorded roll angle rather than trying to identify straight lines in the photo. This can be an advantage when the scene contains lines or structures that are not actually level. Lightroom's `Upright Level` tool may mistake such elements for a reference and produce an incorrect result.

Comparison using Lightroom's `Upright Level`:

<a href="images/Straighten Control 4.jpg" target="_blank">
  <img src="images/Straighten Control 4.jpg" alt="Straighten Control 4" style="width: 1000px;"/>
</a>

Using Focus Point Viewer's Straighten Images function:

<a href="images/Straighten Control 6.jpg" target="_blank">
  <img src="images/Straighten Control 6.jpg" alt="Straighten Control 6" style="width: 1000px;"/>
</a>


## 2.5 Configuration and Settings

To open the plugin's settings, select Focus Point Viewer from the list of installed plugins in Lightroom's Plug-in Manager:

`File → Plug-in Manager`

The settings page is organized into several sections. The available settings depend on the plugin version and operating system. Settings that are only available in V4 or on Windows are identified accordingly.

If you are unsure what a particular setting does, click the `[?]` symbol next to it to open the corresponding explanation in this manual. A `[?]` symbol near the border of the settings window refers to a group of settings; otherwise, it refers to an individual setting.

| Section | Purpose | Availability |
|---|---|---|
| [Display](#251-display) | Window size, display scaling and display modes | V3 / V4; some settings Windows only |
| [Second Screen](#252-second-screen) | Enable Second Screen mode and configure its behavior and layout | V4 only |
| [Marker Appearance](#253-marker-appearance) | Customize the size, color and visibility of focus point and detection markers | V3 / V4 |
| [User Interface](#254-user-interface) | Configure keyboard shortcuts, tagging controls and text display | V3 / V4 |
| [Straightening](#255-straightening) | Configure how images are straightened and how existing adjustments are handled | V3 / V4 |
| [Logging](#256-logging) | Configure diagnostic logging and access the plugin log | V3 / V4 |
| [Updates](#257-updates) | Enable or disable automatic update checks | V3 / V4 |

<br>

### 2.5.1 Display

This section contains settings that control the size and appearance of the Focus Point Viewer window.

<img src="images/Settings - Display.jpg" alt="Settings - Display"/>
<br><br>

<span id="screen-scaling"></span>
<span id="help-display-scale-factor"></span>
**_Display scale factor_**. Windows only. Default setting: `Auto`

Windows' display scaling settings affect the size of the plugin window. The plugin therefore needs to take the system's display scale factor into account when calculating the dimensions of its dialogs, ensuring that they fit on the screen.

With `Auto`, the plugin automatically detects the system's scale factor and adjusts its window dimensions accordingly.

**Tip:** Alternatively, you can select a fixed scale factor (100%, 125%, 150%, etc.) matching the value configured in Windows under `Settings → System → Display → Scale`. This avoids querying the Windows registry through the external `REG.EXE` command each time the plugin is opened.
<br><br>

<span id="help-window-size-reference"></span>
**_Window size reference_**. V4 only. Default setting: `Automatic`

This setting determines which display is used as the reference when calculating the dimensions of the plugin window.

The setting has at least two options:

1. **Automatic (Lightroom Display):** The display on which the Lightroom application is running.
2. **Main Display:** The system's main display.
3. An additional entry is provided for each additional display connected to the computer.

<img src="images/Settings - Window Size Reference.jpg" alt="Settings - Window Size Reference.jpg"/>

Please note that selecting a display here does **not** determine where the plugin window will open. It only determines which display's dimensions are used to calculate the window size.
<br><br>

<span id="size-of-plugin-window"></span>
<span id="help-plugin-window-size"></span>
**_Plugin window size_**. Default setting: `L`

This setting lets you choose the size of the plugin window.

In V3, you select one of eleven predefined sizes, ranging from `XS` (40%) to `4XL` (90%).

<img src="images/Settings - Plugin Window Size.jpg" alt="Settings - Plugin Window Size.jpg"/>

In V4, the window size is adjusted using a slider, providing the same range of sizes.

The percentage determines the size of the displayed photo relative to the dimensions of the Lightroom application window (V3) or the selected window size reference (V4).

You can also change the window size while the plugin is open by using the `<` and `>` keyboard shortcuts.

In the Metadata Viewer, this setting determines the height of the dialog. Its width is determined by the header line, which contains the two filter fields and the hint text.
<br><br>

<span id="help-display-mode"></span>

***Display mode***. V4 only. Default setting: `Preview Image` on Windows, `Direct View` on macOS.

This setting determines how the photo and its markers are displayed in Focus Point Viewer.

V4 supports three display modes on both Windows and macOS:

- `Preview Image (Fast)`: Uses full rectangle overlays for improved marker visibility, making it easier to distinguish and interpret focus points, face-detection markers, and subject-detection markers. This mode retrieves a preview from Lightroom's preview cache and is usually **fast** when a suitable preview is available. If no suitable preview can be obtained, the plugin automatically falls back to `Export Image`.
- `Export Image (Reliable)`: Provides the same visual benefits as `Preview Image` and additionally applies **output sharpening for improved detail visibility**. This mode uses Lightroom's Export functionality to create a JPEG image and requires more processing time.
- `Direct View (Live)`: Displays the photo directly through Lightroom's internal Develop rendering engine. It provides the **fastest** startup and reflects **live** updates as you make adjustments to the photo in Lightroom. Focus point and detection markers are displayed using corner markers instead of full rectangles.

The choice of display mode depends on your preferences for marker visibility, photographic detail visibility, performance, and live updates.

**Tip**: For a detailed comparison, including platform-specific limitations and recommendations, see [Display Modes](V4-New-Features.md#2-display-modes) in *What's New*.
<br><br>

<span id="performance-control"></span>
<span id="help-preview-image-settings"></span>
**_Preview Image_**. Windows only.

These two settings control how the plugin handles the generation of preview images. They are available in V3 and V4 when running on Windows.

<img src="images/Settings - Preview Image.jpg" alt="Settings - Preview Image"/>

The time required to generate the image displayed in Focus Point Viewer can significantly affect how long it takes for the plugin window to open. In particular, Lightroom may need to generate a preview before the plugin can display it. If the window takes considerably longer than one to two seconds to open, it is usually quicker to stop waiting for the preview and generate the image using Lightroom's Export functionality instead.
<br><br>
**_Use Export Image if a preview is not available within x seconds_**. Default setting: `On`, `0.5` seconds

When enabled, the plugin waits for the specified time for Lightroom to provide a preview. If no preview becomes available within that period, the plugin uses `Export Image` instead.

This prevents long waiting times when Lightroom needs to generate a preview from the original image.

**_Show a progress notification after x seconds_**. Default setting: `On`, `0.5` seconds

When enabled, the plugin displays a progress notification if image generation takes longer than the specified time.

For a detailed explanation of preview generation and its impact on startup time, see [How to reduce long wait times when opening the plugin window on Windows](#how-to-reduce-long-wait-times-when-opening-the-plugin-window-on-windows).
<br><br>

### 2.5.2 Second Screen

V4 only.

Second Screen mode allows you to keep Focus Point Viewer open while continuing to work in Lightroom. The plugin opens in an independent window, and the displayed photo can automatically follow the current Lightroom selection.

<img src="images/Settings - Second Screen.jpg" alt="Settings - Second Screen"/>

**_Second Screen mode_**. Default setting: `On`

Set this option to `On` to enable Second Screen mode.

When set to `Off`, Focus Point Viewer uses the traditional modal dialog behavior of V3. Lightroom cannot be accessed while the plugin is open.

**_Behavior_**. Options: `Interactive`, `Follow Lightroom`

When Second Screen mode is enabled, you can choose between two behaviors:

- `Follow Lightroom`: Focus Point Viewer follows the photo selected in Lightroom. This is particularly useful in a multi-screen setup, where you can work in Lightroom on one screen while viewing the corresponding photo in Focus Point Viewer on another.
- `Interactive`: Focus Point Viewer is the primary window for interaction. Keyboard shortcuts operate on the displayed photo, while Lightroom remains accessible for tasks such as selecting photos or changing plugin settings.

For a more detailed explanation of the two behaviors, their practical applications and known limitations, see [Second Screen Mode](V4-New-Features.md#1-second-screen-mode) in *What's New*.

**_Aspect ratio for Photo View_**. Default setting: `Auto`

This setting determines the aspect ratio of the photo display area in Second Screen mode.

For `Interactive` operation, the `Auto` setting provides the same adaptive window layout as the traditional modal dialog in V3. The window layout automatically adjusts to the aspect ratio of the displayed photo.

When using `Follow Lightroom`, it may be preferable to select a fixed aspect ratio so that the window maintains a consistent layout when switching between landscape and portrait photos. Images are centered within the reserved display area, while the information panel remains aligned on the right.
<br><br>

### 2.5.3 Marker Appearance

<span id="viewing-options"></span>
This section contains settings that let you customize the appearance of the focus points, face-detection, and subject-detection markers.

<img src="images/Settings - Marker Appearance.jpg" alt="Settings - Marker Appearance"/>

**_Size of active AF-point markers (focus-pixels)_**. Default setting: `Medium`

Depending on the camera maker and model, active AF points may be reported with dimensions (width and height) or as a focus-pixel, which provides only a position (x, y).

For focus points with dimensions, the plugin displays a marker using the size reported by the camera. For focus-pixels, you can choose how they are displayed: as a small box, or as a medium or large box with a center dot. The center dot indicates the focus-pixel position, while the surrounding box makes the marker easier to see. 

**_Appearance of active AF-point markers_**. Default setting: `Red`

You can choose between three colors for displaying focus points identified as being in focus: red, green, and blue.

**_Appearance of user-selected AF-point markers_**. Default setting: `White`

You can choose between four colors for displaying focus points selected by the user when focusing: white, black, blue, and red.

**Tip:** The red option is useful for Canon and OM System cameras when using Back-Button Focus (BBF), as it allows selected focus points to be displayed in the same color as active AF-point markers.

**_Appearance of inactive AF-point markers (DSLR)_**. Default setting: `Gray`

Inactive AF points are part of the DSLR autofocus-point layout but are not used to focus the image.

You can choose between three colors (gray, white, and black) or select `Invisible` to hide inactive focus point markers entirely. This effectively removes the background AF-point layout from view.

**_Appearance of face-detection and subject-detection markers_**. Default setting: `Yellow`

You can choose between three colors for displaying markers identifying detected faces and subjects: yellow, orange, and blue.
<br><br>

### 2.5.4 User Interface

This section contains settings that let you customize the appearance and functionality of the plugin's user interface.

<img src="images/Settings - User Interface.jpg" alt="Settings - User Interface"/>

<span id="text-input-field-for-keyboard-shortcuts"></span>
<span id="text-input-field-for-keyboard shortcuts"></span>
**_Appearance of the text input field for keyboard shortcuts_**. Default setting: `Regular`

The text input field used to capture keyboard shortcuts is visible by default, making it easier to see whether it has [keyboard focus](#important-technical-note-on-keyboard-shortcuts).

You can customize its appearance using the following options:
- `Invisible`: Hides the input field.
- `Small`: Displays a narrow input field without an `Input` text label.
- `Regular`: <br>
    <img src="images/Settings - Text Input Field.jpg" alt="Settings - Text Input Field"/>  
  Displays a larger input field that can accommodate at least 10 characters, along with a text label and a link to the [keyboard shortcuts section](#keyboard-shortcuts) of the manual.

<span id="keyboard-layout"></span>
**_Keyboard layout_**. Default setting: `Not initialized`

Some keyboard shortcuts involve key combinations that produce different characters on different keyboard layouts, for instance the `Shift` + `0`–`9` shortcuts used for rating and assigning color labels. This is why the plugin needs to know which keyboard layout is in use to interpret keyboard shortcuts correctly.

The first time you use a keyboard shortcut, a dialog prompts you to select your keyboard layout.

<img src="images/Settings - Keyboard Layout.jpg" alt="Settings - Keyboard Layout"/>

The predefined options cover a wide range of keyboard layouts. Additional layouts can be added on request. Note that, in this context, *keyboard layout* refers only to the characters produced by the `0`–`9` keys in the top row of the keyboard, not to the entire keyboard layout.

<span id="enable-controls-for-tagging"></span>
**_Enable mouse and keyboard controls for flagging, rating, and applying color labels to photos_**. Default setting: `On`

Turn this setting off to hide the tagging controls in the Focus Point Viewer and disable the related keyboard shortcuts.

<span id="enable-controls-for-straightening"></span>
**_Enable mouse and keyboard controls for straightening photos_**. Default setting: `On`

Turn this setting off to hide the straightening controls in the Focus Point Viewer and disable the related keyboard shortcuts.

<span id="truncate-or-wrap-long-strings"></span>
<span id="truncate-or-wrap-long-text"></span>
**_Truncate or wrap text after x characters_**. Default setting: `On`, `32` characters

This setting determines how long strings, such as metadata values or file names, are displayed.

When enabled, strings longer than the specified limit are truncated. You can set the limit to between 10 and 100 characters.

Truncated strings end with an ellipsis (...). The full text is available in a tooltip when you hover over the string with the mouse. A few selected metadata tags are displayed with line wrapping instead.
<br><br>


<span id="straightening-options"></span>
### 2.5.5 Straightening

These settings control how [Straighten Images](#24-straighten-images) operates.

<img src="images/Settings - Straightening.jpg" alt="Settings - Straightening"/>

**_Overwrite existing crop angle setting_**. Default setting: `Off`

Enable this option to apply roll angle compensation even if the photo already has a crop angle set in Lightroom's `Crop & Straighten` tool. The existing crop angle is replaced by the straightening angle, rather than having the two angles added together.

**_Warn before overwriting_**. Default setting: `Off`

When enabled, a dialog appears in interactive mode and asks you to confirm the overwrite.

**_Overwrite existing Transform settings_**. Default setting: `Off`

Enable this option to apply roll angle compensation even if the photo already has `Transform` settings applied, such as one of Lightroom's `Upright` modes or individual `Transform` adjustments.

**_Warn before overwriting_**. Default setting: `Off`

When enabled, a dialog appears in interactive mode and asks you to confirm the overwrite.

**_Apply straightening only for roll angles between x and y degrees (in either direction)_**. Default setting: `Off`

Enable this option to restrict roll angle compensation to a specified range of angles.

The lower limit prevents small, often barely noticeable camera tilts from triggering Lightroom cropping. The upper limit lets you exclude larger angles that may represent an intentional creative choice rather than an unintended camera tilt. For example, a photo taken with the camera tilted 25° horizontally might be intended to look that way.

Both limits apply symmetrically to positive and negative roll angles. In Lightroom's `Crop & Straighten` tool, positive values rotate the image clockwise and negative values rotate it counterclockwise.

Example:

Applying straightening only for angles between 0.2° and 10° means that no straightening (and cropping) will occur for angles between -0.2° and 0.2°, or for angles outside the range of -10° to 10°.

**_Apply a calibration offset of x degrees to the roll angle_**. Default setting: `Off`

If your camera's level gauge is not correctly calibrated, you can specify an offset in degrees to compensate for the resulting measurement error. This offset is added to the roll angle compensation applied by the plugin when straightening photos.

**_When to open the summary dialog after straightening_**. Default setting: `Skipped Images`

Select the minimum condition that will trigger the summary dialog at the end of the straightening process. The available options are listed in order of increasing severity.

For example, the default setting, `Skipped Images`, displays the summary if any images were skipped or if warnings or errors occurred. Selecting `Errors` displays the summary only if errors occurred; skipped images and warnings alone will not trigger it.
<br><br>

<span id="logging"></span>
### 2.5.6 Logging

**_Logging level_**. Default setting: `Auto`

Logging records events and messages generated while the plugin is running. The log file provides a chronological record of what happened and can be useful for troubleshooting, analyzing performance, and diagnosing unexpected behavior.

<img src="images/Settings - Logging.jpg" alt="Settings - Logging"/>

In Focus Point Viewer, logging serves three main purposes:

1. Provide additional details about warnings and errors, for example:
   - Why focus points cannot be displayed for a photo:
     - [No focus points recorded](Understanding-Focus-Results.md#no-focus-points-recorded)
     - [Focus info missing from file](Understanding-Focus-Results.md#focus-info-missing-from-file)
   - Details about processing when [straightening images in batch mode](#24-straighten-images)

   Recommended logging level: `Auto`

2. Measure the time required to open the plugin window. The log provides timing information that can help you fine-tune the settings that [control preview image generation](#performance-control).

   Recommended logging level: `Auto` or `Info`

3. Help the developer diagnose unexpected behavior. If the plugin does not work as expected, the log can provide information needed to identify the cause, for example:
   - [Severe error encountered](Understanding-Focus-Results.md#severe-error-encountered)
   - Other unexpected errors reported by the plugin

   Recommended logging level: `Debug`

Log messages are assigned a severity level. When you select a logging level, messages at that level and all higher severity levels are written to the log file. The available levels, from lowest to highest, are:

| Level | Information logged |
|---|---|
| `None` | No logging output. No log file created. |
| `Error` | Error messages. |
| `Warning` | Errors and warnings. |
| `Info` | Errors, warnings and information about progress and intermediate results. |
| `Debug` | Errors, warnings, information and debug details. No noticeable slowdown. |
| `Full` | Full debug information, including complete EXIF data. May slow down the plugin. |
| `Auto`* | Same as `Info`. Recommended setting. No noticeable slowdown. |

\* With `Auto`, the log file is cleared for each image processed. As a result, it contains information only for the current or most recently processed photo. With all other logging levels, the log file is cleared when the plugin starts.

With `Auto`, the `Check log` button is displayed only if errors or warnings occurred.

<img src="images/Settings - Logging, Errors encountered.jpg" alt="Settings - Logging, Errors encountered"/>  <img src="images/Settings - Logging, Warnings encountered.jpg" alt="Settings - Logging, Warnings encountered"/>

For all other logging levels, the `Check log` button is always displayed.

<img src="images/Settings - Logging, Information collected.jpg" alt="Settings - Logging, Information collected"/>

The log file is named `FocusPoints.log` and is stored in Lightroom's `LrClassicLogs` folder.

**_Plugin log: Show log file_**

Click `Show log file` to open an Explorer or Finder window with the log file selected.
<br><br>

### 2.5.7 Updates

**_Check for updates_**. Default setting: `On`

When enabled, the plugin checks for updates while it is running by retrieving information about the latest release from GitHub.

The settings page displays the result of an update check performed while the plugin was running. If an update is available, you can click the `Open URL` button to view the corresponding release notice on GitHub.

However, the best place to see if there is an update is in the `Plugin Status` section of the Info View.

<a href="images/Settings - Updates 1.jpg" target="_blank">
  <img src="images/Settings - Updates 1.jpg" alt="Settings - Updates 1" style="width: 1000px;"/>
</a>

Clicking the `Open URL` button opens the corresponding release page on GitHub. There, you can inspect the release contents and decide whether you want to proceed with the update.

After downloading an update, follow the [installation instructions](#21-installation) to install it.
<a href="images/Settings - Updates 2.jpg" target="_blank">
  <img src="images/Settings - Updates 2.jpg" alt="Settings - Updates 2" style="width: 700px;"/>
</a>

After downloading an update, follow the [installation instructions](#21-installation) to install.
<br><br>


# 3. Display of Focus Points
The subchapters in this section describe in more detail which features are supported by the plugin for individual camera makers and specific lines or models. In this context, "feature" means visualization of:

* User-selected focus points/areas
* Focus point(s) used by the camera to produce a sharp image
* Detected faces
* Detected subjects (animals, airplanes, cars, trains, etc.)
* Inactive AF points (to visualize the complete AF layout of DSLRs)

The plugin uses different colors to visualize these elements (see [User Interface](#user-interface)).

The extent to which these features can be supported for a given camera model ultimately depends on a) the availability of the corresponding data in the EXIF `MakerNotes` and b) the fact whether this information is known to ExifTool.

Even if certain data is recorded by a camera manufacturer, this does not mean that it is "available". `MakerNotes` is a proprietary metadata section that contains manufacturer-specific information that is not standardized across different brands. Camera makers can use this information to diagnose camera issues, for instance.

The Focus Points plugin fully relies on what [ExifTool](https://exiftool.org/) is able to decode and display. Which in turn doesn't fall from the sky, but it's a collaborative effort by camera owners worlwide that are willing to contribute and [go where no man has gone before](https://exiftool.org/#boldly) and decode the unknown.

## 3.1 Canon

Supported features:

|                                       macOS                                   |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:---------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------------------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>    |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |        red             | Active AF point represented by a focus area with dimensions reported by the camera            |
|   <img src="images/af_selected.png" alt="selected" style="width: 29px;"/>   |   <img src="images/af_selected_win.png" alt="selected" style="width: 29px;"/>   |       white            | User-selected AF point<sup>2</sup>                                                                |
|   <img src="images/af_inactive.png" alt="inactive" style="width: 20px;"/>   |   <img src="images/af_inactive_win.png" alt="inactive" style="width: 20px;"/>   |       gray             | Inactive AF point — part of the DSLR AF point array, but not used to focus the image   |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>       |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |      yellow            | Face or subject detected by the camera (Mirrorless)                                 |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>
<sup>2</sup> User-selected AF points will also be displayed for shots taken with Back-Button Focus (BBF).

Canon focus point information in EXIF metadata always refers to an area within the frame. Focus point areas are specified by their coordinates (x, y) and dimensions (height, width). Therefore, for Canon focus points, you can select the color of the marker, but not its size.

Canon records focus distance as two values: a lower and an upper value.

### 3.1.1 Canon DSLR



When using the optical viewfinder, Canon DSLRs rely on a dedicated phase-detection autofocus (PDAF) sensor. Its AF points have predefined positions and dimensions that form a model-specific grid.

Some Canon DSLRs also support autofocus in Live View using the imaging sensor. The focus areas recorded in the metadata may therefore differ in position or dimensions from the predefined AF points in the viewfinder grid.

Canon DSLR metadata does not include information about face or subject detection, so you won't see any corresponding detection frames.

### Examples

<a href="images/Canon 1.jpg" target="_blank">
  <img src="images/Canon 1.jpg" alt="Canon 1" style="width: 1000px;"/>
</a>

**1DX Mark III.** Shot taken using PDAF with `4 point` AF point expansion. The marker representing the locked focus point is displayed in red, while the additional selected focus points are displayed in white. The fields of the AF point grid are shown in gray. Canon DSLRs do not record a camera roll angle, so straightening images is not supported.
<br><br>

<a href="images/Canon 2.jpg" target="_blank">
  <img src="images/Canon 2.jpg" alt="Canon 2" style="width: 1000px;"/>
</a>

**5D Mark IV.** Shot taken in Live View. The active AF point is displayed in green for better visibility.
<br><br>

<a href="images/Canon 13.jpg" target="_blank">
  <img src="images/Canon 13.jpg" alt="Canon 13" style="width: 1000px;"/>
</a>

**5DS R.** The inactive AF points are hidden, leaving only the active AF point visible. To achieve this, set `Appearance of inactive focus point markers (DSLR)` to `Invisible` in the [Marker Appearance](#253-marker-appearance) settings.
<br><br>

<a href="images/Canon 3.jpg" target="_blank">
  <img src="images/Canon 3.jpg" alt="Canon 3" style="width: 1000px;"/>
</a>

**5D Mark IV.** Photo taken with [Back-Button Focus](Understanding-Focus-Results.md#back-button-focus-bbf) (BBF).

As with a shot where focusing is performed by pressing the shutter button halfway, Canon records the position of the selected focus point at the time of capture when using BBF. However, the focus point is stored in the `AFPointsSelected` metadata tag rather than in `AFPointsInFocus`. That's why it is displayed as a user-selected AF point. The Focus Result Message indicates that the camera did not report successful focus acquisition at the time of capture.

Note that the area under the white box is not sharp; the microphone's top is in focus. The photographer used the center AF point to focus on the microphone with the back button, then recomposed the frame before taking the shot. In this situation, the focus point display is not useful.
<br><br>

<a href="images/Canon 11.jpg" target="_blank">
  <img src="images/Canon 11.jpg" alt="Canon 11" style="width: 1000px;"/>
</a>

**5D Mark III.** The focus point recorded by the camera does not correspond to the location of the subject in the final composition. The photo was taken using the [Focus-and-Recompose](Understanding-Focus-Results.md#focus-and-recompose) technique. The photographer used the center AF point to focus on the person in the foreground, then recomposed the frame while keeping the shutter button half-pressed. In such situations, the focus point display is not useful.
<br><br>


### 3.1.2 Canon Mirrorless

Canon mirrorless models feature a hybrid autofocus system. The focus information recorded in EXIF is always represented in the same format: the coordinates (x, y), width, and height of the focus areas used to focus the shot. The plugin uses this information to visualize the focus points.

### Examples

<a href="images/Canon 4.jpg" target="_blank">
  <img src="images/Canon 4.jpg" alt="Canon 4" style="width: 1000px;"/>
</a>

**R3.** AI Servo AF with subject detection `Animals` and eye detection `Auto`. The R3 does not record a camera roll angle, so straightening images is not supported.
<br><br> 

<a href="images/Canon 5.jpg" target="_blank">
  <img src="images/Canon 5.jpg" alt="Canon 5" style="width: 1000px;"/>
</a>

**R5 Mark II.** AI Servo AF with subject detection `People`. AF Tracking has detected a `Person` with `Head`, `Face` and `Eye`. The left eye has been used to focus the image. 
<br><br> 

<a href="images/Canon 6.jpg" target="_blank">
  <img src="images/Canon 6.jpg" alt="Canon 6" style="width: 1000px;"/>
</a>

**R1.** Subject detection is set to `People`, with `Basketball` selected under `Sport Events`. AF Tracking has detected a `Person` with `Body` and `Face`. `Face` has been used to focus the image.
<br><br> 

<a href="images/Canon 12.jpg" target="_blank">
  <img src="images/Canon 12.jpg" alt="Canon 12" style="width: 1000px;"/>
</a>

**R5 Mark II.** Subject detection `People`. AF Tracking has used the `Left` `Eye` of the detected `Person` to focus the image. Straightening has been applied to this photo to let the pillars appear perfectly vertical. 
<br><br> 

<a href="images/Canon 7.jpg" target="_blank">
  <img src="images/Canon 7.jpg" alt="Canon 7" style="width: 1000px;"/>
</a>

**R5 Mark II.** Subject detection `Auto`. AF Tracking has detected a `Person` with `Body`, `Head`, and `Face`. `Face` has been used to focus the image.
<br><br>

<a href="images/Canon 8.jpg" target="_blank">
  <img src="images/Canon 8.jpg" alt="Canon 2" style="width: 600px;"/>
</a>

**R8 Mark II.** Subject detection `Auto`. AF Tracking has detected an `Animals (cat)` with `Eye`. `Eye` has been used to focus the image.
<br><br> 

<a href="images/Canon 9.jpg" target="_blank">
  <img src="images/Canon 9.jpg" alt="Canon 9" style="width: 1000px;"/>
</a>

**R1.** When you're taking photos of flat subjects, the focus point display on the Canon R-series can sometimes look a bit weird.
<br><br> 

<a href="images/Canon 10.jpg" target="_blank">
  <img src="images/Canon 10.jpg" alt="Canon 10" style="width: 1000px;"/>
</a>

**R5.** Photo taken with [Back-Button Focus](Understanding-Focus-Results.md#back-button-focus-bbf) (BBF).  

As with a shot where focusing is performed by pressing the shutter button halfway, Canon records the position of the selected focus point at the time of capture when using BBF. However, the focus point is stored in the `AFPointsSelected` metadata tag rather than in `AFPointsInFocus`. That's why it is displayed as a user-selected AF point. The Focus Result Message indicates that the camera did not report successful focus acquisition at the time of capture.
<br><br>

## 3.2 Nikon

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
|   <img src="images/af_inactive.png" alt="inactive" style="width: 20px;"/>    |   <img src="images/af_inactive_win.png" alt="inactive" style="width: 20px;"/>   |   gray     | Inactive AF point — part of the DSLR AF point array, but not used to focus the image     |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>



The logic for interpreting Nikon-specific autofocus data has been developed to reproduce the focus-point display in NX Studio and Capture NX-D. While interpreting AF data from Nikon Z cameras is relatively straightforward, Nikon DSLRs have presented a greater challenge. Nikon stores different types of AF information in different places, and the available information and its interpretation vary between models.

I'd like to take this opportunity to thank [Warren Hatch](https://www.warrenhatchimages.com/) for his great support in deciphering and correctly interpreting Nikon AF information!

Nikon's AF metadata uses two different ways to represent focus areas.

For contrast-detection AF (CAF), the metadata provides the coordinates (x, y) and dimensions (height, width) of the focus area.

For phase-detection AF (PDAF), the metadata provides the name of one or more focus points (e.g., A1, C6, E4). The plugin maps these identifiers to pixel coordinates using the AF-point layout for the respective camera model.

In both cases, the plugin determines the position and size of the displayed marker from the camera-specific information. You can select the marker color, but not its size.

Nikon metadata includes certain subject-detection information, such as the selected subject type. However, ExifTool does not currently decode the positional information needed to display separate face- or subject-detection frames.

### 3.2.1 Nikon DSLR

Most Nikon DSLRs use a dedicated phase-detection autofocus (PDAF) sensor when shooting through the optical viewfinder.

Live View autofocus works differently, depending on the camera model. Many Nikon DSLRs use contrast-detection AF on the imaging sensor, while some later models, such as the D780, use hybrid phase-detection/contrast-detection AF.

The position and size of the PDAF focus points are determined by the camera model's individual AF-sensor layout. These points cover only part of the image frame. For DSLRs with limited focus coverage, the plugin displays the complete AF-point matrix alongside the active AF point or points.

### Examples

<a href="images/Nikon 1a.jpg" target="_blank">
  <img src="images/Nikon 1a.jpg" alt="Nikon 1a" style="width: 1000px;"/>
</a>

**D7500.** Photo taken using Single-point AF. The active AF point is highlighted within the matrix of 51 AF points.
<br><br>

<a href="images/Nikon 1b.jpg" target="_blank">
  <img src="images/Nikon 1b.jpg" alt="Nikon 1b" style="width: 1000px;"/>
</a>
The same photo displayed with the inactive AF points hidden, leaving only the active AF point visible. To achieve this, set `Appearance of inactive focus point markers (DSLR)` to `Invisible` in the [Marker Appearance](#253-marker-appearance) settings.
<br><br>

<a href="images/Nikon 2.jpg" target="_blank">
  <img src="images/Nikon 2.jpg" alt="Nikon 2" style="width: 1000px;"/>
</a>

**D850.** Photo taken using Single Area AF. The active AF point is highlighted within the matrix of 55 user-selectable AF points (out of a total of 153).
<br><br>

<a href="images/Nikon 3.jpg" target="_blank">
  <img src="images/Nikon 3.jpg" alt="Nikon 3" style="width: 1000px;"/>
</a>

**D850, Group Area AF.** The photo was taken with Back-Button Focus (BBF). The `AF Activation` tag indicates that autofocus is configured to be activated using the `AF-ON` button only, rather than by half-pressing the shutter button.

Unlike Canon, Nikon reports the focus points selected at the time of capture as active AF points. ExifTool also defines an `AFPointsSelected` tag, but it is not consistently available across all Nikon models. Nikon's NX Studio likewise does not distinguish between active and selected focus points.
<br><br>

<a href="images/Nikon 4.jpg" target="_blank">
  <img src="images/Nikon 4.jpg" alt="Nikon 4" style="width: 1000px;"/>
</a>

**D5600.** This appears to be a Focus-and-Recompose shot: the focus point recorded by the camera does not coincide with either person in the final composition. The display shows which AF point was used to acquire focus, but not where the focused subject ended up after recomposition. In such situations, the focus point display can be misleading.
<br><br>

<a href="images/Nikon 5.jpg" target="_blank">
  <img src="images/Nikon 5.jpg" alt="Nikon 5" style="width: 1000px;"/>
</a>

**D500.** Live View shot using contrast-detection AF. The focus area can vary in size depending on the shooting conditions.
<br><br>

<a href="images/Nikon 6.jpg" target="_blank">
  <img src="images/Nikon 6.jpg" alt="Nikon 6" style="width: 1000px;"/>
</a>

**D780.** Live View shot using hybrid AF. Several of the 81 sensor-based AF areas are displayed as active.
<br><br>


### 3.2.2 Nikon Mirrorless

Nikon's mirrorless cameras feature a hybrid autofocus system that combines phase-detection AF (PDAF) and contrast-detection AF (CAF). The recorded focus information can reflect either method, depending on the camera model and shooting conditions.

In practice, PDAF-related focus information appears relatively often in files from earlier models such as the Z6, but less frequently in files from newer models such as the Z9.

Nikon's Z cameras use on-sensor autofocus points distributed across a much larger portion of the image frame than the dedicated AF sensors in DSLRs.

The number of selectable AF points varies by camera model. For example, the Z6 offers 273 points, while the Z7, Z8, and Z9 offer 493.

ExifTool also uses an 81-point (9 × 9) grid to represent certain AF-area information from some earlier hybrid-detection models. This metadata representation should not be confused with the camera's total number of selectable AF points.

Unlike DSLRs, Nikon Z cameras use on-sensor AF systems that cover a much larger portion of the image frame. Displaying all unused AF points would therefore add little useful information, so the plugin displays only the points reported as used.

### Examples

<a href="images/Nikon 10.jpg" target="_blank">
  <img src="images/Nikon 10.jpg" alt="Nikon 10" style="width: 1000px;"/>
</a>

**Z9.** Subject detection `People`. The camera is configured for Back-Button Focus, with `AF Activation` set to `AF-On Only`.
<br><br>

<a href="images/Nikon 11.jpg" target="_blank">
  <img src="images/Nikon 11.jpg" alt="Nikon 11" style="width: 1000px;"/>
</a>

**Z6 III.** Single-frame shooting. Subject detection `Animals`.
<br><br>

<a href="images/Nikon 12.jpg" target="_blank">
  <img src="images/Nikon 12.jpg" alt="Nikon 12" style="width: 1000px;"/>
</a>

**Z8.** Subject detection `Auto`. Continuous shooting; this is the ninth frame in the burst.<br><br>

<a href="images/Nikon 13.jpg" target="_blank">
  <img src="images/Nikon 13.jpg" alt="Nikon 13" style="width: 1000px;"/>
</a>

**Z7.** On some of the first Nikon mirrorless models, focus information for flat subjects tended to be represented using the PDAF grid, as illustrated in this example.
<br><br>
 

## 3.3 Sony

Supported features:


|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
| <img src="images/af_infocusdot.png" alt="infocusdot" style="width: 20px;"/>  | <img src="images/af_infocusdot_win.png" alt="infocusdot" style="width: 20px;"/> |    red     | Active AF point represented by the pixel coordinates reported by the camera<sup>2</sup> |
|   <img src="images/af_inactive.png" alt="inactive" style="width: 20px;"/>    |   <img src="images/af_inactive_win.png" alt="inactive" style="width: 20px;"/>   |       gray        | Focal-plane phase-detection AF point used during focusing      |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>
<sup>2</sup> In manual focus mode, the marker may correspond to an MF Assist indicator.

Sony stores the position of the active focus point in the `FocusLocation` tag. Newer models also provide a `FocusFrameSize` tag, which specifies the dimensions of the focus frame centered on that position.

When the focus frame size is not available in the metadata, the marker is treated as a focus-pixel. Its appearance can then be customized using the `Size of focus-pixel markers` setting. The available options are a small box, or a medium or large box with a center dot.

Sony records face-detection information in the metadata of many α-series mirrorless and RX-series compact cameras. Focus Points can therefore display yellow face-detection frames even for older models, including cameras for which AF-point information cannot be decoded from the metadata.

### Examples

<a href="images/Sony 1.jpg" target="_blank">
  <img src="images/Sony 1.jpg" alt="Sony 1" style="width: 1000px;"/>
</a>

**α9.** The focus point recorded by the camera is indicated by the center dot. The box is only there to make the dot more visible.

Note that the `Straighten` control is disabled. Although Sony cameras may record roll-angle information, ExifTool does not currently decode it. Consequently, Straighten Images is not supported for Sony cameras.
<br><br>

<a href="images/Sony 2.jpg" target="_blank">
  <img src="images/Sony 2.jpg" alt="Sony 2" style="width: 1000px;"/>
</a>

**α9 II.** Focal-plane phase-detection AF points used during focusing are displayed in gray.

In contrast to Canon and Nikon, ExifTool decodes relatively little information about Sony's AF menu settings. This is why the `Focus Information` section is rather empty. Sony also lacks a focus distance tag, so there is no `Depth of Field` section.
<br><br>

<a href="images/Sony 3.jpg" target="_blank">
  <img src="images/Sony 3.jpg" alt="Sony 3" style="width: 1000px;"/>
</a>

**α9 III.** The camera records the dimensions of the active focus area in the metadata. The plugin uses this information to determine the size of the focus marker.
<br><br>

<a href="images/Sony 4.jpg" target="_blank">
  <img src="images/Sony 4.jpg" alt="Sony 4" style="width: 600px;"/>
</a>

**α6600.** The detected face is marked by a yellow frame. The focus is on the eye.
<br><br>

<a href="images/Sony 5.jpg" target="_blank">
  <img src="images/Sony 5.jpg" alt="Sony 5" style="width: 1000px;"/>
</a>

**α7R IV.** Two faces were detected, and one eye was used for focusing.
<br><br>

<a href="images/Sony 6.jpg" target="_blank">
  <img src="images/Sony 6.jpg" alt="Sony 6" style="width: 600px;"/>
</a>

**α1 II.** ExifTool decodes relatively few AF-setting entries compared with the Canon R5 Mark II. Additional AF information may be present in the metadata, but it is not currently exposed by ExifTool.
<br><br>

<a href="images/Sony 7.jpg" target="_blank">
  <img src="images/Sony 7.jpg" alt="Sony 7" style="width: 1000px;"/>
</a>

**α1.** The photo was taken in Manual Focus (MF) mode. The camera recorded a focus-area position over the portrait depicted on the coin. This may indicate that the photographer used this position to magnify the corresponding image area for precise manual focusing. However, the available metadata cannot tell us whether magnification was actually used or which magnification method, if any, was involved.
<br><br>
Examples from Sony RX-series cameras:

<a href="images/Sony 8.jpg" target="_blank">
  <img src="images/Sony 8.jpg" alt="Sony 8" style="width: 600px;"/>
</a>

**RX10 IV.** The yellow frame identifies the detected face; the red marker indicates the eye used for focusing.
<br><br>

<a href="images/Sony 9.jpg" target="_blank">
  <img src="images/Sony 9.jpg" alt="Sony 9" style="width: 1000px;"/>
</a>

**RX100 VII.** The red marker shows the recorded focus location. Gray markers indicate the focal-plane phase-detection AF points used during focusing.
<br><br>


## 3.4 Fujifilm

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
| <img src="images/af_infocusdot.png" alt="infocusdot" style="width: 20px;"/>  | <img src="images/af_infocusdot_win.png" alt="infocusdot" style="width: 20px;"/> |    red     | Active AF point represented by the pixel coordinates reported by the camera<sup>2</sup> |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or subject detected by the camera                                                   |
|       <img src="images/af_crop.png" alt="crop" style="width: 20px;"/>        |       <img src="images/af_crop_win.png" alt="crop" style="width: 20px;"/>       |   black    | Area of the image used by the camera in crop mode                                        |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>
<sup>2</sup> In manual focus mode, the marker may correspond to an MF Assist indicator.

Fujifilm metadata contains detailed information about both face and subject recognition. Depending on the detected subject, the metadata can identify a person's head, face, and eyes; an animal's or bird's body, head, and eyes; or specific parts of vehicles, aircraft, and trains. The positions and types of these detected elements are recorded in the same metadata structure.

Fujifilm stores the position of the active focus point in the `FocusPixel` tag as a pair of pixel coordinates (x, y). The tag does not include the dimensions of the focus area, so these positions are treated as focus-pixels.

For better visualization, you can customize the marker size and color using the settings under [Marker Appearance](#253-marker-appearance).

The Fujifilm X-T5 and certain later models record `RollAngle` information, allowing photos taken with these cameras to be straightened using the plugin.

However, the recorded value has limited precision. Camera tilts of approximately −1° to +1° may be reported as 0°. Consequently, a photo may still be slightly tilted even when the recorded `RollAngle` is 0°.


### Examples

<a href="images/Fujifilm 5.jpg" target="_blank">
  <img src="images/Fujifilm 5.jpg" alt="Fujifilm 5" style="width: 1000px;"/>
</a>

**X-T5.** Fujifilm provides comprehensive information on camera and AF settings in the photo's metadata. A face was detected, but no eyes. This is also reflected in `SubjectElementTypes`, which lists only `Head`.

The `Straighten` control is disabled because the recorded `RollAngle` is 0°. The photo is not perfectly straight, but the limited precision of the recorded value means that small camera tilts may not be reflected in the metadata.
<br><br>

<a href="images/Fujifilm 1.jpg" target="_blank">
  <img src="images/Fujifilm 1.jpg" alt="Fujifilm 1" style="width: 1000px;"/>
</a>

**GFX100 II.** Two heads, two faces, and two pairs of eyes were detected, as indicated by the yellow markers. The active focus point is slightly offset from the detected eye. This illustrates that subject detection and autofocus positioning are separate processes: detecting an eye does not necessarily mean that the active focus point will be positioned on it.
<br><br> 

<a href="images/Fujifilm 2.jpg" target="_blank">
  <img src="images/Fujifilm 2.jpg" alt="Fujifilm 2" style="width: 1000px;"/>
</a>

**X-H2S.** Subject detection identified the bird's head and right eye. Straighten Images is not supported because this camera does not provide usable `RollAngle` information.
<br><br>

<a href="images/Fujifilm 3.jpg" target="_blank">
  <img src="images/Fujifilm 3.jpg" alt="Fujifilm 3" style="width: 1000px;"/>
</a>

**X-T5.** Four birds were detected, with different levels of detail. In addition to the coordinates of the detected elements, their types are listed in `SubjectElementTypes`.
<br><br>

<a href="images/Fujifilm 4.jpg" target="_blank">
  <img src="images/Fujifilm 4.jpg" alt="Fujifilm 4" style="width: 1000px;"/>
</a>

**GFX100RF.** Fujifilm provides particularly detailed subject-detection information. In this example, the metadata identifies the detected animal's body, head, face, and both eyes.
<br><br>

<a href="images/Fujifilm 6.jpg" target="_blank">
  <img src="images/Fujifilm 6.jpg" alt="Fujifilm 6" style="width: 1000px;"/>
</a>

**X100VI.** The photo was taken in MF mode, but the camera still recorded the selected focus area. The red marker therefore indicates the selected area, not necessarily the location where the photographer actually focused.

Fujifilm mirrorless cameras in the X and GFX series can also record a focus-area position in Manual Focus (MF) mode. This position corresponds to the focus area selected when the photo was taken, but does not necessarily indicate where the photographer actually focused.

The selected focus area can serve different purposes in MF mode. For example, it can be used with **Instant AF** to perform an autofocus operation at that location. Alternatively, the photographer may use **Focus Check** to magnify the selected area for precise manual focusing.

However, the available metadata does not reveal which of these functions, if any, was used. The selected focus area may also simply have been left at an arbitrary position, as in the following example:

<a href="images/Fujifilm 9.jpg" target="_blank">
  <img src="images/Fujifilm 9.jpg" alt="Fujifilm 9" style="width: 1000px;"/>
</a>

**X-E4.** Another example of a focus area recorded in MF mode. The metadata identifies the selected position but cannot reveal whether it was used for Instant AF, focus magnification, or neither.
<br><br>

<a href="images/Fujifilm 7.jpg" target="_blank">
  <img src="images/Fujifilm 7.jpg" alt="Fujifilm 7" style="width: 1000px;"/>
</a>

**X-E5.** Photo taken using Back-Button Focus (BBF). The photographer initially focused on the camera's grip, but the focus area recorded at the time of capture is positioned over the lens.

With Fujifilm cameras, the focus-area position recorded when the shutter is released corresponds to the focus area selected at that time. If the photographer recomposes after focusing or moves the focus area to a different position—for example, to use it for exposure metering—the recorded position may no longer correspond to where autofocus was originally performed. In such situations, the focus point display can be misleading.
<br><br>

<a href="images/Fujifilm 8.jpg" target="_blank">
  <img src="images/Fujifilm 8.jpg" alt="Fujifilm 8" style="width: 1000px;"/>
</a>

**X-E5.** This appears to be a Focus-and-Recompose shot. The focus point recorded by the camera does not coincide with the area that appears sharpest in the final image. The marker shows the recorded focus-area position, which may differ from the subject's position when focus was acquired. In such situations, the focus point display can be misleading.
<br><br>

<a href="images/Fujifilm 10.jpg" target="_blank">
  <img src="images/Fujifilm 10.jpg" alt="Fujifilm 10" style="width: 600px;"/>
</a>

**FinePix X100.** A face is detected and outlined in yellow; the red marker indicates the recorded focus point. Focus Points also supports compact FinePix models released from 2007 onward.
<br><br>


## 3.5 Olympus

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
| <img src="images/af_infocusdot.png" alt="infocusdot" style="width: 20px;"/>  | <img src="images/af_infocusdot_win.png" alt="infocusdot" style="width: 20px;"/> |    red     | Active AF point represented by the pixel coordinates reported by the camera |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or subject detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>



Since 2008, Olympus has used a common format for recording autofocus information across its camera lines. The format first appeared in later E-System DSLR models, such as the E-420, E-520, E-620, and E-5, and was subsequently adopted in all Olympus mirrorless models, beginning with the E-M5 in 2012.

The `AFPointSelected` tag stores the focus-point position as coordinates expressed as percentages of the image width and height. Focus Points converts these coordinates to pixel positions for display. The marker size and color can be customized in the plugin settings.

Earlier E-System models use the `AFAreas` tag instead. This tag provides fixed-size focus areas, which are displayed without a center dot.

Straighten Images is supported for the Olympus E-M1 Mark III, E-M5 Mark III, and E-M10 Mark III, which record `RollAngle` information in their metadata.

### Examples

<a href="images/Olympus 1.jpg" target="_blank">
  <img src="images/Olympus 1.jpg" alt="Olympus 1" style="width: 600px;"/>
</a>

**E-M1 Mark III.** A typical display for Olympus cameras that use the `AFPointSelected` metadata format. The camera records a single focus position. The `Straighten` control is disabled because the recorded `RollAngle` is 0°.
<br><br>

<a href="images/Olympus 2.jpg" target="_blank">
  <img src="images/Olympus 2.jpg" alt="Olympus 2" style="width: 600px;"/>
</a>

**E-M1 Mark III.** By setting the active AF-point marker size to `Small` and its color to green, the display resembles the focus-point visualization in OM Workspace.
<br><br>

<a href="images/Olympus 3.jpg" target="_blank">
  <img src="images/Olympus 3.jpg" alt="Olympus 3" style="width: 1000px;"/>
</a>

**E-M1 Mark III.** Olympus `MakerNotes` also contain information about face and eye detection.

Olympus cameras store two sets of recognized faces, with up to eight faces per set. The position of a face may differ between the two sets, or a face detected in one set may be absent from the other. Since the metadata does not indicate which set contains the more reliable information, and combining the two sets is not practical, Focus Points displays all faces from both sets using yellow detection frames.
<br><br>

<a href="images/Olympus 5.jpg" target="_blank">
  <img src="images/Olympus 5.jpg" alt="Olympus 5" style="width: 600px;"/>
</a>

**E-620.** An example of a photo for which no focus point was recorded. The `AFSearch` tag has a value of `Not Ready`, indicating that the camera did not report the autofocus search as complete in the metadata.

This situation can occur, for example, when using Release Priority, which allows the shutter to be released before autofocus is ready, or when using Back-Button Focus, where releasing the shutter does not necessarily trigger another autofocus operation.
<br><br>

<a href="images/Olympus 4.jpg" target="_blank">
  <img src="images/Olympus 4.jpg" alt="Olympus 4" style="width: 1000px;"/>
</a>

**E-1.** The plugin supports the entire Olympus E-System. The benefit of displaying focus points for older DSLR models is limited because some have very few AF points (the E-1, for example, has only three). Nevertheless, support was relatively straightforward because these older models store focus-area information in a format similar to that used by later Olympus cameras.

Instead of `AFPointSelected`, they use the `AFAreas` tag to describe the focus area. This is displayed as a fixed-size marker without a center dot.

<sup>3</sup> With a camera that has only a few AF points, photographers often focus on the desired subject and then recompose by panning the camera while holding the shutter button halfway down. Although this technique can produce excellent results, the original focus location cannot be reconstructed reliably from the recorded AF point. The indicator can still be useful for action photography, where focus-and-recompose is less practical.
<br><br>

## 3.6 OM System

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera |
|   <img src="images/af_selected.png" alt="selected" style="width: 29px;"/>    |   <img src="images/af_selected_win.png" alt="selected" style="width: 29px;"/>   |   white    | User-selected AF point<sup>2</sup>                                                                   |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or subject detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>
<sup>2</sup> User-selected AF points will also be displayed for shots taken with Back-Button Focus (BBF).

OM System cameras have a dedicated section because their `MakerNotes` contain additional autofocus and subject-detection information that Focus Points can interpret.

This makes it possible to visualize not only the AF area selected by the photographer and the focus area reported by the camera, but also the frames used for subject detection. These correspond to the frames shown in the viewfinder or on the camera display when shooting with Subject Detection enabled.

### 3.6.1 OM System - AF Selection

With Subject Detection turned off, the AF area selected by the user is displayed in white. The focus area reported by the camera is displayed using the color selected in the plugin settings.

The size of the focus area cannot be customized because its dimensions are determined by the camera. The center of the focus area coincides with the position recorded in the `AFPointSelected` tag.

The following examples show the active and user-selected AF areas with Subject Detection turned off: 

<a href="images/OM System 4.jpg" target="_blank">
  <img src="images/OM System 4.jpg" alt="OM System 4" style="width: 600px;"/>
</a>

Single AF Area selected<br><br>

<a href="images/OM System 2.jpg" target="_blank">
  <img src="images/OM System 2.jpg" alt="OM System 2" style="width: 1000px;"/>
</a>

Small AF Area selected<br><br>

<a href="images/OM System 1.jpg" target="_blank">
  <img src="images/OM System 1.jpg" alt="OM System 1" style="width: 600px;"/>
</a>

Medium AF Area selected<br><br>

<a href="images/OM System 3.jpg" target="_blank">
  <img src="images/OM System 3.jpg" alt="OM System 3" style="width: 1000px;"/>
</a>

Custom AF Area selected<br><br>

### 3.6.2 OM System - Subject Detection

The plugin visualizes the subject-detection frames recorded by the camera. These correspond to the frames shown in the viewfinder or on the camera display at the time of capture, depending on the selected subject-detection mode:

<img src="images/OM System 5.jpg" alt="OM System 5" style="width: 650px;"/>

Subject and subject-detail detection frames are displayed in yellow. The focus area is displayed using the color specified in the plugin settings. Its size cannot be customized because the dimensions are determined by the camera.

The center of the focus area coincides with the position recorded in the `AFPointSelected` tag.

### Examples

**Birds:**

<a href="images/OM System 6.jpg" target="_blank">
  <img src="images/OM System 6.jpg" alt="OM System 6" style="width: 1000px;"/>
</a>

**OM-1.** The bird's body and head are detected; focus is on the head.
<br><br>

<a href="images/OM System 7.jpg" target="_blank">
  <img src="images/OM System 7.jpg" alt="OM System 7" style="width: 1000px;"/>
</a>

**OM-1.** The bird's body, head, and eye are detected; focus is on the eye.
<br><br>

<a href="images/OM System 20.jpg" target="_blank">
  <img src="images/OM System 20.jpg" alt="OM System 20" style="width: 600px;"/>
</a>

**OM-1.** The bird's body and eye are detected; focus is on the eye.
<br><br>

**Dogs & Cats:**

<a href="images/OM System 8.jpg" target="_blank">
  <img src="images/OM System 8.jpg" alt="OM System 8" style="width: 1000px;"/>
</a>

**OM-1.** The dog's body and head are detected; focus is on the head.
<br><br>

<a href="images/OM System 9.jpg" target="_blank">
  <img src="images/OM System 9.jpg" alt="OM System 9" style="width: 1000px;"/>
</a>

**OM-1.** The same subject and scene, but with more detailed detection: the head and eye are now detected, and focus is on the eye.
<br><br>


**Motorsports:**

<a href="images/OM System 10.jpg" target="_blank">
  <img src="images/OM System 10.jpg" alt="OM System 10" style="width: 1000px;"/>
</a>

**OM-1.** A racing car is detected, with separate frames identifying the vehicle and driver. Focus is on the driver.
<br><br>

<a href="images/OM System 11.jpg" target="_blank">
  <img src="images/OM System 11.jpg" alt="OM System 11" style="width: 1000px;"/>
</a>

**OM-1.** A motorcycle is detected, with separate frames identifying the vehicle and driver. Focus is on the driver.
<br><br>

<a href="images/OM System 12.jpg" target="_blank">
  <img src="images/OM System 12.jpg" alt="OM System 12" style="width: 1000px;"/>
</a>

**OM-1.** A car is detected, with separate frames identifying the chassis and front. Focus is on the front.
<br><br>

<a href="images/OM System 13.jpg" target="_blank">
  <img src="images/OM System 13.jpg" alt="OM System 13" style="width: 1000px;"/>
</a>

**OM-1.** The go-kart is identified as a racing car. The vehicle and driver are detected, and focus is on the driver.
<br><br>

**Airplanes:**

<a href="images/OM System 14.jpg" target="_blank">
  <img src="images/OM System 14.jpg" alt="OM System 14" style="width: 1000px;"/>
</a>

**OM-1.** A passenger/transport plane is detected. The yellow frame outlines the aircraft, while a smaller frame identifies the cockpit area. Focus is on the cockpit.
<br><br>

<a href="images/OM System 15.jpg" target="_blank">
  <img src="images/OM System 15.jpg" alt="OM System 15" style="width: 1000px;"/>
</a>

**OM-1.** Another passenger/transport plane example, with focus on the cockpit.
<br><br>

<a href="images/OM System 16.jpg" target="_blank">
  <img src="images/OM System 16.jpg" alt="OM System 16" style="width: 1000px;"/>
</a>

**OM-1.** A small plane is detected. The focus area is positioned over the cockpit.
<br><br>

<a href="images/OM System 17.jpg" target="_blank">
  <img src="images/OM System 17.jpg" alt="OM System 17" style="width: 1000px;"/>
</a>

**OM-1.** A fighter jet is detected. The focus area is positioned over the cockpit.
<br><br>

**Trains**

<a href="images/OM System 18.jpg" target="_blank">
  <img src="images/OM System 18.jpg" alt="OM System 18" style="width: 1000px;"/>
</a>

**OM-1.** The train is detected, with a separate frame identifying the driver's compartment. Focus is on the driver's compartment.
<br><br>

**Human**

<a href="images/OM System 19.jpg" target="_blank">
  <img src="images/OM System 19.jpg" alt="OM System 19" style="width: 1000px;"/>
</a>

**OM-1 Mark II.** Human subject detection is enabled. Yellow frames identify detected people and their body or head areas. The active focus area is positioned on the player in the green jersey.
<br><br>


## 3.7 Panasonic

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
| <img src="images/af_infocusdot.png" alt="infocusdot" style="width: 20px;"/>  | <img src="images/af_infocusdot_win.png" alt="infocusdot" style="width: 20px;"/> |    red     | Active AF point represented by the pixel coordinates reported by the camera |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>

Like Olympus, Panasonic has used a largely consistent format for recording autofocus information since 2008. This format is shared across its camera lines, from mirrorless models to bridge and compact cameras. As a result, a wide range of Panasonic cameras is supported.

### Examples

<a href="images/Panasonic 1.jpg" target="_blank">
  <img src="images/Panasonic 1.jpg" alt="Panasonic 1" style="width: 1000px;"/>
</a>

**G1.** The `AFPointPosition` metadata tag records the center position of the primary AF area as normalized X/Y coordinates. It does not include the dimensions of the focus area, so the position is initially treated as a focus-pixel.

Recent Lumix models also support the `AFAreaSize` tag, which provides the dimensions of the AF area used in subject-detection modes. When `AFAreaSize` is available, `AFPointPosition` represents the center of that area.
<br><br>

<a href="images/Panasonic 2.jpg" target="_blank">
  <img src="images/Panasonic 2.jpg" alt="Panasonic 2" style="width: 1000px;"/>
</a>

**GH7.** Panasonic also records face-detection positions in its EXIF `MakerNotes`. This information is available in recent Lumix mirrorless models and in at least some compact cameras. For example, a 2012 Lumix ZS20 sample uses the same format for face-detection frames.
<br><br>

<a href="images/Panasonic 3.jpg" target="_blank">
  <img src="images/Panasonic 3.jpg" alt="Panasonic 3" style="width: 600px;"/>
</a>

**S5 II.** For the Lumix models covered here, no usable focus-distance information is available in the metadata. Consequently, the Focus Information section provides little beyond the focus mode and AF area mode.
<br><br>


## 3.8 Leica

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
| <img src="images/af_infocusdot.png" alt="infocusdot" style="width: 20px;"/>  | <img src="images/af_infocusdot_win.png" alt="infocusdot" style="width: 20px;"/> |    red     | Active AF point represented by the pixel coordinates reported by the camera |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or subject detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>

Although the plugin can display AF metadata for many Leica cameras dating back to the beginning of the century, focus-point display is supported only for selected models in two groups:

- Recent SL and Q models with the required firmware versions (Leica metadata)
- Older C, C-Lux, V-Lux, and D-Lux models (Panasonic metadata)

The information available depends on the camera model.

| Camera Model | Introduced | Focus Points | Focus Mode | AF Mode | Focus Range | AF Detection | Straighten | 
|:-------------|:---------------:|:---------------------------:|:-------------------:|:----------------:|:--------------------:|:--------------------:|:--------------------:|
| SL3-P        | 2026 | ✓³ | ✓ | ✓ | ✓ | ✓³ | ✓ |
| SL3 / SL3-S    | 2024 | ✓² | ✓ | ✓ | ✓ | ✓² | ✓ |
| Q3 / Q3M / Q3 43  | 2023 | ✓¹ | ✓ | ✓ | ✓ | ✓¹ | ✓ |
| SL2-S        | 2020 | - | ✓ | ✓ | ✓ | - | - |
| SL2          | 2019 | - | ✓ | ✓ | ✓ | - | - |
| Q2           | 2019 | - | ✓ | ✓ | ✓ | - | - |
| CL           | 2017 | - | ✓ | ✓ | ✓ | - | - |
| TL2          | 2017 | - | ✓ | ✓ | ✓ | ✓| - |
| TL           | 2016 | - | ✓ | ✓ | ✓ | - | - |
| SL           | 2015 | - | ✓ | ✓ | ✓ | - | - |
| Q            | 2015 | - | ✓ | ✓ | ✓ | - | - |
| C⁴           | 2013 | ✓ | ✓ | ✓ | - | - | - |
| C-Lux⁴       | 2006 | ✓ | ✓ | ✓ | - | - | - |
| V-Lux⁴       | 2006 | ✓ | ✓ | ✓ | - | - | - |
| D-Lux⁴       | 2003 | ✓ | ✓ | ✓ | - | - | - |


**Legend:**

**Legend:**

✓ Supported  
— Not supported

1. Starting with firmware version 4.1.
2. Starting with firmware version 4.2.
3. Starting with firmware version 4.2.
4. Identical to, or based on a shared platform with, a Panasonic counterpart.

**Focus Mode:** AF-S, AF-C, MF, etc.
**AF Mode:** Spot, Field, Zone, Tracking, Face Detection, etc.

### Examples

<a href="images/Leica 4.jpg" target="_blank">
  <img src="images/Leica 4.jpg" alt="Leica 4" style="width: 1000px;"/>
</a>

**Q3 43 MONO.** Displaying all available information.
<br><br>

<a href="images/Leica 1.jpg" target="_blank">
  <img src="images/Leica 1.jpg" alt="Leica 1" style="width: 1000px;"/>
</a>

**Q3.** This photo was taken with `AF Detection` set to `Animal`. The cat's eye is in focus.
<br><br>

<a href="images/Leica 5.jpg" target="_blank">
  <img src="images/Leica 5.jpg" alt="Leica 5" style="width: 1000px;"/>
</a>

**Q3 MONO.** This photo was taken with `AF Mode` set to `Eye/Face/Body Detection`. The active AF point recorded by the camera is close to the eye.
<br><br>

<a href="images/Leica 2.jpg" target="_blank">
  <img src="images/Leica 2.jpg" alt="Leica 2" style="width: 1000px;"/>
</a>

**SL2-S.** Basic focus information only: Focus Mode and AF Mode. No focus-point data is available.
<br><br>

<a href="images/Leica 3.jpg" target="_blank">
  <img src="images/Leica 3.jpg" alt="Leica 3" style="width: 600px;"/>
</a>

**D-Lux 8.** The Leica D-Lux 8 shares a platform with the Panasonic Lumix LX series and therefore provides a similar focus-point display.
<br><br>


## 3.9 Hasselblad

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera<sup>2</sup>            |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>
<sup>2</sup> In manual focus mode, the marker may correspond to an MF Assist indicator.

Focus Points supports focus-point display and related focusing metadata for the following Hasselblad cameras:

- X2D II 100C
- X2D 100C
- CFV 100C/907X
- X1D II 50C
- X1D 50C
- CFV II 50C/907X

The available information varies by camera model.

Straighten Images is not currently supported for Hasselblad cameras because Focus Points does not yet recognize a usable roll-angle value in their image metadata.

| Camera Model | Introduced | Focus Points | Focus Mode¹ | Focus Point Mode² | MF Assist Status³ | Tracking Status⁴ | Subject Detection Status⁵ |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| X2D II 100C | 2025 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| CFV 100C/907X | 2024 | ✓ | ✓ | – | * | – | – |
| X2D 100C | 2022 | ✓ | ✓ | – | * | – | – |
| CFV II 50C/907X | 2020 | ✓ | ✓ | – | – | – | – |
| X1D II 50C | 2019 | ✓ | ✓ | – | – | – | – |
| X1D 50C | 2016 | ✓ | ✓ | – | – | – | – |

**Legend:**

✓ Supported<br>
– Not supported<br>
\* Insufficient test images to decode the information<br>


¹ Focus modes: AF-S and MF; AF-C is supported only by the X2D II 100C.

² Focus point modes (X2D II 100C): Spot, Expand Spot, Custom, Wide.

³ MF Assist status: On, Off.

⁴ Tracking status: On, Off (Ready), On (Active).

⁵ The metadata indicates when a subject is detected, but does not record the selected detection type (Human, Cat/Dog, or Vehicle).


### Examples

<a href="images/Hasselblad 1.jpg" target="_blank">
  <img src="images/Hasselblad 1.jpg" alt="Hasselblad 1" style="width: 600px;"/>
</a>

**X2D II 100C.** An overview of the focus-related information available for this camera.
<br><br>

<a href="images/Hasselblad 5.jpg" target="_blank">
  <img src="images/Hasselblad 5.jpg" alt="Hasselblad 5" style="width: 1000px;"/>
</a>

**X2D II 100C.** This photo was taken using manual focus. The displayed focus point corresponds to the area that the camera's Auto Zoom MF Assist function would magnify.
<br><br>

<a href="images/Hasselblad 6.jpg" target="_blank">
  <img src="images/Hasselblad 6.jpg" alt="Hasselblad 6" style="width: 1000px;"/>
</a>

**CFV 100C/907X.** Basic focus information: focus point and focus mode.
<br><br>

<a href="images/Hasselblad 7.jpg" target="_blank">
  <img src="images/Hasselblad 7.jpg" alt="Hasselblad 7" style="width: 1000px;"/>
</a>

**X2D 100C.** Basic focus information: focus point and focus mode.
<br><br>

<a href="images/Hasselblad 2.jpg" target="_blank">
  <img src="images/Hasselblad 2.jpg" alt="Hasselblad 2" style="width: 1000px;"/>
</a>

**X1D II 50C.** Basic focus information: focus point and focus mode.
<br><br>

<a href="images/Hasselblad 3.jpg" target="_blank">
  <img src="images/Hasselblad 3.jpg" alt="Hasselblad 3" style="width: 1000px;"/>
</a>

**X2D II 100C.** This photo was taken using manual focus. The displayed focus point corresponds to the area where MF Assist 'Auto Zoom' would be if enabled if selected. 

<a href="images/Hasselblad 4.jpg" target="_blank">
  <img src="images/Hasselblad 4.jpg" alt="Hasselblad 4" style="width: 1000px;"/>
</a>

**X1D 50C.** Basic focus information: focus point and focus mode.
<br><br>


## 3.10 Pentax

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
|   <img src="images/af_selected.png" alt="selected" style="width: 29px;"/>    |   <img src="images/af_selected_win.png" alt="selected" style="width: 29px;"/>   |   white    | User-selected AF point                                                                   |
|   <img src="images/af_inactive.png" alt="inactive" style="width: 20px;"/>    |   <img src="images/af_inactive_win.png" alt="inactive" style="width: 20px;"/>   |   gray     | Inactive AF point — part of the DSLR AF-point layout, but not reported as being in focus for this image     |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>

Pentax metadata provides information for visualizing:

* AF points used by the camera to focus the image
* User-selected focus points and areas
* Detected faces
* Inactive AF points, allowing the complete AF-point layout to be displayed

The exact level of support depends on the camera model. For example, face-position markers are not supported for the K-5 and earlier models, although some of these cameras do support face-detection AF in Live View.

On Pentax DSLRs with both an optical viewfinder and Live View, viewfinder shooting uses a dedicated phase-detection AF sensor. Live View normally uses contrast-detection AF on the imaging sensor. 

Some models also offer phase-difference AF as an option in the Live View AF settings. When selected, the Live View display temporarily disappears while the dedicated AF sensor performs focusing.

Pentax uses a separate metadata structure for contrast-detect AF-point information. ExifTool documents the `CAFPointInfo` structure for the K-01 and later models. The number and arrangement of focus areas vary by camera model. For example, the K-01 uses 100 areas in a 10 × 10 grid; the K-3 and K-3 II use 45 areas in a 9 × 5 grid; and the K-1 and K-1 II use 35 areas in a 7 × 5 grid.


**Straighten Images** is supported for the K-7 and later Pentax models for which Focus Points can read a usable `RollAngle` value from the metadata. However, the reported values are not always reliable, so the straightening results should be checked visually.

- In the sample files examined, the recorded values occur in 0.5° increments.
- The reported roll angle does not always correspond to the actual camera tilt. Consequently, images straightened using this information may not appear level.
- In sample images from some older Pentax models, values of −45° or +45° occur that bear no relation to the apparent tilt in the photograph.

Despite these limitations, Focus Points supports straightening for the models that provide this information. The usefulness of the result depends on the individual image and the accuracy of the recorded value.

### Examples

<a href="images/Pentax 1a.jpg" target="_blank">
  <img src="images/Pentax 1a.jpg" alt="Pentax 1a" style="width: 1000px;">
</a>

**KP.** Viewfinder shot using `Expanded Area 9-point (S)`. This mode uses one user-selected AF point and eight peripheral backup points in AF-C. The AF point reported as being in focus is displayed in red, the other points in the selected area in white, and the remaining AF points in gray.

The same photo displayed with inactive AF points hidden:

<a href="images/Pentax 1b.jpg" target="_blank">
  <img src="images/Pentax 1b.jpg" alt="Pentax 1b" style="width: 1000px;">
</a>

To achieve this, set `Appearance of inactive focus point markers (DSLR)` to `Invisible` in the [Marker Appearance](#253-marker-appearance) settings.
<br><br>

<a href="images/Pentax 2.jpg" target="_blank">
  <img src="images/Pentax 2.jpg" alt="Pentax 2" style="width: 1000px;">
</a>

**K-3 Mark III.** Photo taken with viewfinder, "Zone Select" focus area (21 AF points) selected, AF-C and "Continuous" drive mode. 

Note that numerous AF-related settings and AF-C control settings (AF hold, focus sensitivity, point tracking) for the shot are listed in "Focus Information".
<br><br>

<a href="images/Pentax 3a.jpg" target="_blank">
  <img src="images/Pentax 3a.jpg" alt="Pentax 3a" style="width: 1000px;">
</a>

**K-3 Mark III.** Viewfinder shot using `AF-C` and `Expanded Area M` (five user-selected AF points plus 60 peripheral backup points).  
The active AF point is displayed in red, the other four selected points in white, and the peripheral backup points in gray.

Same image with the peripheral backup points hidden. The active AF point (red) and the four other selected points (white) remain visible.

<a href="images/Pentax 3b.jpg" target="_blank">
  <img src="images/Pentax 3b.jpg" alt="Pentax 3b" style="width: 1000px;">
</a>
<br><br>

In Live View, focus areas are arranged in a rectangular grid. The `CAFPointInfo` metadata structure identifies the active and selected areas but does not provide position data for the remaining areas. Consequently, Focus Points does not display inactive-area markers for them.

<a href="images/Pentax 4.jpg" target="_blank">
  <img src="images/Pentax 4.jpg" alt="Pentax 4" style="width: 600px;">
</a>

**K-01.** Live View shot using `Multiple AF Points`, with four of the camera's 100 available AF areas selected. The remaining areas are not displayed.
<br><br>

<a href="images/Pentax 5.jpg" target="_blank">
  <img src="images/Pentax 5.jpg" alt="Pentax 5" style="width: 1000px;">
</a>

**K-3 Mark III.** Live View shot using `Contrast-detect Auto Area`. In this example, Focus Points displays the AF areas in a 5 × 5 grid.
<br><br>

<a href="images/Pentax 6.jpg" target="_blank">
  <img src="images/Pentax 6.jpg" alt="Pentax 6" style="width: 1000px;">
</a>

**K-1.** Live View shot using `Multiple AF Points`, with nine areas selected from the camera's 35 areas arranged in a 7 × 5 grid.
<br><br>

The availability of face markers in Focus Points depends on whether the image metadata contains usable face-position information. This is separate from the camera's own face-detection autofocus capabilities: Pentax offered Face Recognition AF in Live View on the K-7 in 2009, and the K-5 also supports face-detection AF in Live View.

<a href="images/Pentax 7.jpg" target="_blank">
  <img src="images/Pentax 7.jpg" alt="Pentax 7" style="width: 600px;">
</a>

**K-1.** Live View shot with a detected face.
<br><br>

<a href="images/Pentax 8.jpg" target="_blank">
  <img src="images/Pentax 8.jpg" alt="Pentax 8" style="width: 1000px;">
</a>

**K-3 Mark III.** Live View shot using `Face Detection`. Two faces and both pairs of eyes are recorded in the face-detection metadata. The red marker indicates the active focus area.

**Note:** The K-3 Mark III records two separate sets of face-detection information. Since the metadata does not indicate which set should take precedence, Focus Points displays both.
<br><br>

<a href="images/Pentax 9.jpg" target="_blank">
  <img src="images/Pentax 9.jpg" alt="Pentax 9" style="width: 1000px;">
</a>

**K-3 Mark III.** Live View shot using `Face Detection`. The camera can detect up to ten faces. Some faces appear twice because two independent sets of face-detection information are recorded. Other faces may appear in only one set. When more than four faces are detected, Focus Points suppresses the eye markers to avoid visual clutter.
<br><br>

The K-3 Mark III can also detect faces and eyes during viewfinder shooting, using its RGBIr metering sensor and real-time scene analysis:

<a href="images/Pentax 10.jpg" target="_blank">
  <img src="images/Pentax 10.jpg" alt="Pentax 10" style="width: 1000px;">
</a>

**K-3 Mark III.** Viewfinder shot using `Auto Area` (all 101 AF points), with `Subject Recognition` enabled.
<br><br>
Support for Pentax DSLRs dates back to the Pentax \*ist D, introduced in 2003.   
On older DSLRs with only a few AF points, the displayed focus-point position can be less useful, particularly when the photographer uses the Focus-and-Recompose technique.

<a href="images/Pentax 11.jpg" target="_blank">
  <img src="images/Pentax 11.jpg" alt="Pentax 11" style="width: 600px;">
</a>

**\*ist D.** The red marker shows the AF point recorded by the camera. It does not coincide with the sharpest part of the subject in the final image. This could be consistent with Focus-and-Recompose, but the metadata alone cannot confirm that.

**Note:** For better visibility the appearance of inactive AF points has been changed in [Marker Appearance settings](#253-marker-appearance) from its default gray color to black.
<br><br>

<a href="images/Pentax 12.jpg" target="_blank">
  <img src="images/Pentax 12.jpg" alt="Pentax 12" style="width: 1000px;">
</a>

**K-3 Mark III.** Although the subject appears sharp, the camera did not record an AF point as being in focus. The selected focus point remains near the center of the frame, away from the subject. This pattern could be consistent with Back-Button Focus followed by recomposition, but the available metadata does not establish that this is what happened.
<br><br>


## 3.11 Ricoh

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or eye detected by the camera                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>

Starting with the GR III, Ricoh's GR cameras use the same AF-related metadata structures as the Pentax K-3 Mark III. This allowed Focus Points to extend its existing Pentax support to the GR III and GR IIIx.

### Examples

<a href="images/Ricoh 1.jpg" target="_blank">
  <img src="images/Ricoh 1.jpg" alt="Ricoh 1"  style="width: 1000px;">
</a>

**GR IIIx.** A single selected AF point, which the camera also reports as being in focus.
<br><br>

<a href="images/Ricoh 3.jpg" target="_blank">
  <img src="images/Ricoh 3.jpg" alt="Ricoh 3"  style="width: 1000px;">
</a>

**GR IIIx.** Multiple AF areas reported as in focus with `Auto-area AF`.
<br><br> 

<a href="images/Ricoh 4.jpg" target="_blank">
  <img src="images/Ricoh 4.jpg" alt="Ricoh 4"  style="width: 1000px;">
</a>

**GR III.** Macro photograph taken using Tracking AF. 
<br><br>

<a href="images/Ricoh 2.jpg" target="_blank">
  <img src="images/Ricoh 2.jpg" alt="Ricoh 2"  style="width: 600px;">
</a>

**GR IIIx.** `Auto-area AF` with two faces and both pairs of eyes detected.
<br><br>

## 3.12 Apple

Supported features:

|                                       macOS                                    |                                         Windows                                     |   Color<sup>1</sup>    | Meaning                                                                                  |
|:----------------------------------------------------------------------------:|:-------------------------------------------------------------------------------:|:----------:|------------------------------------------------------------------------------------------|
|    <img src="images/af_infocus.png" alt="infocus" style="width: 20px;"/>     |    <img src="images/af_infocus_win.png" alt="infocus" style="width: 20px;"/>    |    red     | Active AF point represented by a focus area with dimensions reported by the camera            |
|       <img src="images/af_face.png" alt="face" style="width: 20px;"/>        |       <img src="images/af_face_win.png" alt="face" style="width: 20px;"/>       |  yellow    | Face or eye regions identified by Apple Photos after capture<sup>2</sup>                                                   |

<sup>1</sup> The appearance of markers can be customized in [Marker Appearance](#253-marker-appearance).<br>
<sup>2</sup> These regions result from face analysis performed by Apple Photos after capture. They are not autofocus or face-detection data recorded by the camera.

Apple uses the standard EXIF `SubjectArea` tag to record the location and, where available, dimensions of the main subject area. The use of this tag has remained essentially unchanged since at least the iPhone 5.

Apple's `MakerNotes` contain relatively little autofocus-related information. Some older iPhone models do not even include a separate `Apple` `MakerNotes` section. The focus-area information described above is independent of the `MakerNotes` and is stored in the standard EXIF `SubjectArea` tag.

Recent Apple devices provide additional autofocus-related MakerNotes tags that can be used to extend the Shooting Information section. Examples include `AFPerformance`, `AFMeasuredDepth`, and `AFConfidence`.

ExifTool identifies `AFMeasuredDepth` and `AFConfidence` as values from the time-of-flight-assisted autofocus estimator. The two components of `AFPerformance` are only tentatively understood and may relate to focus distance and focus accuracy, but the available documentation does not provide sufficient detail to interpret these values reliably.

However, the available documentation does not provide sufficient detail to interpret these values reliably.


### Examples

<a href="images/Apple 2.jpg" target="_blank">
  <img src="images/Apple 2.jpg" alt="Apple 2" style="width: 1000px;">
</a>

**iPhone 5.** Focus achieved! :-)
<br><br>

<a href="images/Apple 1.jpg" target="_blank">
  <img src="images/Apple 1.jpg" alt="Apple 1" style="width: 1000px;">
</a>

**iPhone 15 Pro Max.** Night scene. The red frame indicates the subject area recorded in the EXIF `SubjectArea` tag.
<br><br>

<a href="images/Apple 3a.jpg" target="_blank">
  <img src="images/Apple 3a.jpg" alt="Apple 3a" style="width: 1000px;">
</a>

**iPhone 13 Pro.** Portrait photograph. The red marker indicates the camera-recorded subject area, positioned over the woman's face.
<br><br>

<a href="images/Apple 3b.jpg" target="_blank">
  <img src="images/Apple 3b.jpg" alt="Apple 3b" style="width: 1000px;">
</a>

**iPhone 13 Pro.** Original HEIC version of the same capture. The red marker indicates the camera-recorded subject area; the yellow frames show face regions identified by Apple Photos.
<br><br>


# 4 Special Topics

## How to use a keyboard shortcut to run the plugin

Although the plugin supports multi-image operation by selecting multiple images in Lightroom before launching the plugin, navigating Lightroom's menu structure each time you want to use the plugin can be tedious. Using a keyboard shortcut to launch the plugin is much more convenient.

Unfortunately, Lightroom itself does not provide a way to assign keyboard shortcuts to these commands.

Plugins such as [Any Shortcut](https://johnrellis.com/lightroom/anyshortcut.htm) can assign shortcuts only to commands that belong to Lightroom's built-in menus. Commands that Lightroom creates dynamically — such as entries under `Plug-in Extras`, `Edit in`, `Export with Preset` — cannot be assigned shortcuts. Focus Point Viewer falls into this category.

However, at the system level, there are ways to automate the startup of the plugin.

### Windows

On Windows, you can use the free [AutoHotkey](https://www.autohotkey.com/) utility together with a small script to assign a keyboard shortcut to the command `File → Plug-in Extras → Show Focus Point`. The same approach can be used for `Show Metadata` and `Straighten Images`.

The plugin comes with a ready-to-run, compiled AutoHotkey script that defines the following shortcuts:

- `NumPad *` for `Show Focus Point`
- `NumPad /` for `Show Metadata`
- `Ctrl`+`NumPad -` for `Straighten Images`

The AutoHotkey script simulates a user selecting menu items to run a plugin function. Consequently, it depends on the Lightroom version — LR5/6 use different window titles than LrC — and on the user interface language. For example, the menu item `File → Plug-in Extras` has a different name in the German and French versions.

The plugin package currently contains the following scripts to support different Lightroom versions:

| Script                  | Version         |
|-------------------------|-----------------|
| FocusPointsHotkey       | LrC (English)   |
| FocusPointsHotkey_de    | LrC (German)    |
| FocusPointsHotkey_fr    | LrC (French)    |
| FocusPointsHotkey_LR    | LR5/6 (English) |
| FocusPointsHotkey_LR_de | LR5/6 (German)  |

These scripts can be found in the `ahk` subfolder of the focuspoints.lrplugin folder.  
There is a precompiled executable (`.exe`) for each script, as well as the corresponding `.ahk` source file. You can use the source files as a starting point to create your own custom shortcuts if you do not like the predefined keys. 

#### Activate the predefined keyboard shortcuts:

1. Go to the `focuspoints.lrplugin\ahk` folder.
2. Choose the script that matches your Lightroom version and language.
3. Double-click the corresponding executable. An active script is indicated by a green<img src="images/autohotkey_icon.jpg" alt="autohotkey_icon" style="width: 36px;"/>icon in the system tray.
4. Drag the executable to your Windows `Startup` folder, to make the shortcuts available each time you start Windows.

-----

#### Create your own custom keyboard shortcuts:

You can use [FocusPointsHotkey.ahk](../focuspoints.lrplugin/ahk/FocusPointsHotkey.ahk) (or the corresponding `.ahk` file for your setup) as a starting point for creating your own keyboard shortcuts:

1. Download AutoHotkey v2 from https://www.autohotkey.com/ and install it on your system.

2. Open the script file [FocusPointsHotkey.ahk](../focuspoints.lrplugin/ahk/FocusPointsHotkey.ahk) in a text editor. 

3. To define different shortcut keys:

   - Replace `NumpadMult`, `NumpadDiv`, and `^NumpadSub` in the corresponding hotkey definitions with the key combinations you want to use.
   - See the [AutoHotkey documentation on Hotkeys](https://www.autohotkey.com/docs/v2/Hotkeys.htm) and the [List of Keys](https://www.autohotkey.com/docs/v2/KeyList.htm) for the syntax.

    **Example:**
    - To assign the plugin functions to `Win+F`, `Win+M`, and `Win+S`,  
      replace `NumpadMult` with `#f`, `NumpadDiv` with `#m`, and `^NumpadSub` with `#s`.
    - If you prefer `Ctrl+Shift` combinations instead of `Win` shortcuts, use `^+f`, `^+m`, and `^+s`.
    - Save your changes to the file.

4. Double-click `FocusPointsHotkey.ahk` to run the script. In case you didn't introduce any errors, a green<img src="images/autohotkey_icon.jpg" alt="autohotkey_icon" style=" width: 36px;"/>icon in the system tray indicates that the script is active.

5. To make the shortcuts available permanently, place `FocusPointsHotkey.ahk` in your Windows `Startup` folder.<br>


Note:
* Redefining keyboard shortcuts overrides the existing meaning of the corresponding keys in Lightroom. For example, if you set `^f` (Ctrl-F) as the keyboard shortcut for the plugin, it will override the 'Find' command in the 'Library' module. 

* The `MenuSelect` command used in the script relies on the **exact names** of the menu items to identify the command to run. If these names change in a future Lightroom release, the script must be updated accordingly.  
 For example, in LrC 14.5 (German UI), the menu item `Zusatzmoduloptionen` was renamed to `Plug-in-Extras`, causing the script to stop working until it was updated.

<br>

-----

### macOS

On macOS, you can use the built-in **App Shortcuts** feature under `System Settings → Keyboard → Keyboard Shortcuts → App Shortcuts` to assign keyboard shortcuts to Lightroom Classic menu commands.

The following example assigns:

- `F12` to `Show Focus Point`
- `F11` to `Show Metadata`

Note: `NumPad *` and `NumPad /` may not work because macOS sometimes treats NumPad symbols (`*`, `/`, `+`, `-`) the same as the corresponding keys on the main keyboard. For this example, we use function keys instead.

**Steps:**

1. Go to `System Settings → Keyboard → Keyboard Shortcuts → App Shortcuts`.
2. Click `+`.
   - Application: `Adobe Lightroom Classic`
   - Menu Title: "&nbsp;&nbsp;&nbsp;Show Focus Point" (include the three leading spaces)
   - Keyboard Shortcut: Press `F12` (or your desired shortcut)<br>
3. Repeat step 2 for Show Metadata and assign F11 as its keyboard shortcut.
4. Restart Lightroom Classic if the shortcuts don’t show immediately.

**Note:** Depending on your keyboard settings, you may need to hold `Fn` when pressing `F11` or `F12` to use them as standard function keys.

**Note:** You can use other keys or key combinations. Avoid assigning the same shortcut to multiple menu commands or applications. If a shortcut is already in use, the new assignment may not work.

<br>

## How to reduce long wait times when opening the plugin window on Windows

When using `Preview Image` on Windows, the time it takes for the plugin window to open depends largely on whether Lightroom already has a usable preview of the current photo. If one is available, the plugin can usually retrieve it very quickly. Otherwise, Lightroom may need several seconds to generate one.

Preview generation time depends on the image size and system performance. For RAW files, it can range from less than a second to several seconds. The size of the plugin window also affects how long it takes to create the image displayed in Photo View: the larger the window, the larger the image that needs to be generated.

The following chart compares typical plugin startup times for different camera models and different methods of creating the image displayed in [Photo View](#photo-view). Direct View is the display mode used on macOS.

<img src="images/Performance Control 1.jpg" alt="Performance Control 1" style="width: 1000px;"/>

If the plugin window takes more than a second to open, the main reason for the delay is usually the time Lightroom needs to make a usable preview available. However, if the window takes considerably longer than one to two seconds to open, it is usually quicker to stop waiting for the preview and generate the image file using Lightroom's Export function instead.

<span id="performance-control"></span>
Introduced in V3.4, the **Performance Control** feature lets you customize how the image displayed in Photo View is generated.

Once the configured preview timeout has elapsed, the plugin stops waiting for Lightroom to generate a preview and creates the display image using Lightroom's Export function instead. Depending on the camera model, this can be considerably faster than waiting for Lightroom to regenerate a preview. As the chart illustrates for the Nikon Z8 and Z9, switching to Export Image after a short timeout can significantly reduce the time it takes to open the plugin window.

The plugin settings allow you to configure when the plugin should stop waiting for a preview and switch to using Lightroom's Export function.

<img src="images/Performance Control 2.jpg" alt="Performance Control 2" style="width: 600px;"/>

The first setting controls whether the plugin switches from preview acquisition to export and specifies how long it waits for a preview. If this timeout is set to zero, the plugin bypasses the preview stage and proceeds directly to export.

The second setting determines whether a progress indicator is displayed while the plugin waits for an image to be created. The indicator appears after the configured delay and disappears when the plugin window opens. It is useful when the waiting time exceeds 1–2 seconds, as it shows that the plugin is starting up or is still active.

The optimum values for the preview acquisition timeout and the progress indicator delay depend largely on the hardware setup and the type of image files. These, in turn, depend on the camera manufacturer and model. As a result, there is no one-size-fits-all recommendation, and each user must determine the optimal values for their specific environment. The default values — a preview timeout of `0.5 s` and a progress indicator delay of `0.5 s` — should be a good starting point.

To help you find reasonable settings that ensure good overall performance, the log file provides information about how long it takes to create and display the plugin window.

**Example**

Let's look at an example using a photo taken with the Nikon Z9:

<img src="images/Performance Control 3.jpg" alt="Performance Control 3" style="width: 1000px;"/>

We open the same photo three times in the plugin window, each time under different conditions and with different performance settings. The resulting log file shows:

- how quickly a preview could be obtained;
- whether the preview timeout was reached;
- how long it took the plugin window to open.
<br><br>

<img src="images/Performance Control 4.jpg" alt="Performance Control 4" style="width: 1000px;"/>

1. The blue-highlighted log entries correspond to the blue bars in the chart.<br>
   A preview of the image is already available because Lightroom created it when the image was imported. The preview can be obtained instantly, and the plugin window opens in less than one second.

2. The red-highlighted log entries correspond to the red bars in the chart.<br>
   Straightening the image causes the plugin window to refresh. Straightening, cropping, or transforming an image invalidates Lightroom's existing preview, forcing it to regenerate. With the `Use temporary export` setting disabled, the plugin waits for the preview to become available. This takes 6.8 seconds, and the plugin window does not open until 7.63 seconds have elapsed.

3. The orange-highlighted log entries correspond to the orange bars in the chart.<br>
   This is the same image, and no preview is available. This time, the `Use temporary export` setting is enabled with a timeout of 0.5 seconds. After 0.6 seconds, the plugin stops waiting for the preview and uses Export instead. The plugin window opens after 3.5 seconds — less than half the time required in the previous case.

**How can you use this information to determine the optimal settings for your setup?**

For a selection of representative photos, measure how long it typically takes Lightroom to make an already available preview accessible to the plugin. Add a small buffer to this time and use the result as the preview timeout.

If you have a powerful CPU/GPU but export images to a slow hard drive rather than an SSD, experimenting with a higher timeout may improve overall performance.

<br>

## How to create a debug log file

When reporting an issue with Focus Point Viewer, you may be asked to provide a log file generated with the logging level set to `Debug`. The [Logging section](#256-logging) explains the available logging levels and how to configure them.

Here are the steps to generate a debug log file and send it to the developer:

1. Open the plugin settings and locate the `Logging` section. Select `Debug` as the logging level:

   <img src="images/Logging - Debug.jpg" alt="Logging - Debug"/>

2. Run the plugin and reproduce the problem you want to have recorded in the log file.
3. Open the plugin settings again. In the `Logging` section, click `Show file`. This opens Finder (macOS) or File Explorer (Windows) and highlights the log file.
4. Attach the log file to an email and send it to the developer at [focuspoints.plugin@gmail.com](mailto:focuspoints.plugin@gmail.com) 

<br>

# 5. Glossary

This glossary explains the autofocus-related terms used throughout this manual and clarifies how Focus Points uses them.

### Active AF point

The autofocus point that the camera reports as having achieved focus. Focus Points displays it in the configured in-focus marker color, red by default.

### AF point

A position or area used by the camera's autofocus system to acquire or evaluate focus. Depending on the camera and the metadata it records, an AF point may be represented by a position alone or by a position together with its dimensions.

### Back-Button Focus (BBF)

A technique that separates autofocus activation from the shutter release. Instead of activating autofocus by half-pressing the shutter button, the photographer uses a separate button, usually on the back of the camera, to initiate autofocus. Pressing the shutter button later does not trigger autofocus again. Depending on the camera manufacturer, the focus information recorded in the metadata may not reflect this sequence of events. See [Back-Button Focus](Understanding-Focus-Results.md#back-button-focus-bbf) for details.

### Crop Angle

The rotation angle currently applied to a photo in Lightroom. It can be used together with the camera's Roll Angle to determine whether the photo has been straightened.

### Face Detection

A camera function that identifies faces in a scene. When the camera records the corresponding information in its metadata, Focus Points can visualize the detected faces.

### Focus Area

The region associated with an AF point when the camera records both its position and its dimensions. Focus Points displays this region using a marker whose size is based on the dimensions reported by the camera.

### Focus-Pixel

An AF point represented by pixel coordinates (x, y), without information about the dimensions of the focus area. Focus Points uses a configurable marker size to visualize such points.

### Focus and Recompose

A photographic technique in which the photographer first focuses on a subject and then moves the camera to change the composition before taking the picture. The camera records the position of the AF point used to acquire focus, which may no longer correspond to the subject's position in the final photograph. Recomposing can also affect actual focus accuracy. See [Focus and Recompose](Understanding-Focus-Results.md#focus-and-recompose) for details.

### Inactive AF point

An AF point that belongs to the camera's AF-point array but was not used to focus the image. This information is available for some DSLR cameras.

### MakerNotes

Camera-specific metadata recorded by the camera manufacturer. MakerNotes contain information that is often not available in standard EXIF metadata, including autofocus-related information used by Focus Points.

### Marker

A visual element displayed over the photo in Photo View to represent information recorded in the image metadata, such as AF points, focus areas, detected faces, or detected subjects.

### Roll Angle

The horizontal tilt of the camera when the photo was taken, as recorded in the image metadata. Focus Points can use this value to calculate the rotation required to straighten the photo.

### Subject Detection

A camera function that identifies subjects or specific parts of subjects, such as a person's face or eyes, an animal, or a vehicle. Depending on the camera and the available metadata, Focus Points can visualize the detection frames recorded by the camera.

### User-selected AF point

An AF point or area selected by the photographer before or during shooting. Some cameras record this selection separately from the AF point reported as having achieved focus. Focus Points can display both when the required metadata is available.

<br>

# 6. Video Tutorial

Watch [Olivier Rocq's](https://www.olivier-rocq.com/) complete walkthrough of Focus Points, covering installation, configuration, and everyday use. Original video in French. Select your preferred language and audio track in YouTube's video settings.

<a href="https://www.youtube.com/watch?v=1MucW5MCdnI" target="_blank">
  <img src="images/Video Tutorial.jpg" alt="Watch video on YouTube">
</a>

