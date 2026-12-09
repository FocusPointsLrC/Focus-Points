### Current release: [V3.6 updated December 9, 2026](https://github.com/FocusPointsLrC/Focus-Points/releases/tag/v3.6) • Pre-release: [V4 PRE 6](https://github.com/FocusPointsLrC/Focus-Points/releases/tag/v4_pre6) ("Next Level")

<img src="docs/images/ReadMe 1.jpg" alt="Focus Points for Lightroom Classic" style="width:1000px;"/>

## Why Focus Points?

Every photograph tells two stories.

The first is the image itself.

The second is the information your camera recorded while capturing it.

Modern cameras record far more than the final photograph. Along with the image they record autofocus information, subject detection, focus distance, lens settings, camera orientation, and many other details that help explain how the photograph was captured.

Lightroom Classic makes only part of this information available and displays even less.

**Focus Points brings this information together in a single view, allowing you to review each photograph with the information your camera actually recorded.**

While Lightroom Classic now offers a basic display of autofocus points, Focus Points goes much further. It combines the photograph with a detailed visualization of the autofocus information recorded by the camera and relevant camera-specific metadata, much of which Lightroom Classic does not expose. It also supports a wider range of camera manufacturers and offers additional tools such as metadata search and automatic and interactive straightening.

Whether you're trying to understand why a photograph is perfectly sharp, investigate why it isn't, or simply see how your camera behaved in a particular situation, Focus Points helps you see what the camera saw when you pressed the shutter.

### Use Focus Points to...

- See which AF point the camera recorded as in focus.
- Review user-selected AF points and areas.
- Visualize faces and subjects detected by the camera.
- Inspect the information recorded by your camera.
- Search image metadata.
- Straighten images using recorded roll-angle information.
- Rate, flag, and label photographs while reviewing them.

<br>

## Lightroom Versions

Focus Points is compatible with Lightroom Classic subscriptions, as well as the perpetual-license versions of Lightroom 5.7<sup>1</sup> and Lightroom 6.

Focus Points is not compatible with Lightroom Desktop or Adobe Camera Raw. It uses Adobe's Lightroom plug-in SDK, which is supported by Lightroom Classic and the older perpetual-license versions listed above.

<sup>1</sup> LR5.7 does not support tagging photos within the plugin UI or straightening images by applying compensation for camera roll angle, since the required functionality is not supported by Lightroom SDK 5.x. 

<br>

## Supported Cameras

Focus Points supports cameras from the following manufacturers:

**[Canon](docs/Focus-Points.md#31-canon) • [Nikon](docs/Focus-Points.md#32-nikon) • [Sony](docs/Focus-Points.md#33-sony) • [Fujifilm](docs/Focus-Points.md#34-fujifilm) • [Olympus](docs/Focus-Points.md#35-olympus) • [OM System](docs/Focus-Points.md#36-om-system) • [Panasonic](docs/Focus-Points.md#37-panasonic) • [Leica](docs/Focus-Points.md#38-leica) • [Hasselblad](docs/Focus-Points.md#39-hasselblad) • [Pentax](docs/Focus-Points.md#310-pentax) • [Ricoh](docs/Focus-Points.md#311-ricoh) • [Apple](docs/Focus-Points.md#312-apple)**

The [level of support](https://focuspointslrc.github.io/Focus-Points/docs/Focus-Points.html#1-scope-and-limitations) depends on the information recorded by each camera model. Please refer to the [compatibility list](docs/Compatibility.md) to check if your camera is supported.

<br>

## Documentation

The documentation is organized by purpose.

| Document                                                                                 | Purpose |
|------------------------------------------------------------------------------------------|--------------------|
| 📘&nbsp;[**User&nbsp;Manual**](docs/Focus-Points.md)                                     | Complete feature documentation and camera-specific information.<br>Learn how Focus Points works, how to interpret the information displayed by the plugin, and how to get the best results with your camera.<br>**New to Focus Points?** Start with chapters 1 and 2, followed by the section of chapter 3 that applies to your camera.
| 🚀&nbsp;[**Quick&nbsp;Setup&nbsp;Guide**](docs/V4-Quick-Setup-Guide.md)                  | Get started in minutes. Recommended settings, display modes, and the fastest way to configure Focus Points for your workflow.
| ▶️ &nbsp;[**Video Tutorial**](https://youtu.be/1MucW5MCdnI) | Watch [Olivier Rocq's](https://www.olivier-rocq.com/) complete walkthrough of Focus Points, covering installation, configuration, and everyday use. Original video in French. Select your preferred language and audio track in YouTube's video settings. 
| ❓&nbsp;[**FAQ**](docs/V4-FAQ.md)                                                         | Answers to common questions about installation, supported cameras, performance, and everyday usage.
| ⚠️&nbsp;[**Understanding Focus Results**](docs/Understanding-Focus-Results.md)           | Explanations of focus-result messages, warnings, and errors.
| 📝&nbsp;[**Release&nbsp;Notes**](https://github.com/FocusPointsLrC/Focus-Points/releases) | Latest versions, including new features, bug fixes, and compatibility changes.  
| 💬&nbsp;[**Discussions**](https://github.com/FocusPointsLrC/Focus-Points/discussions)    | Questions, ideas and feedback from the community. 

<br>

## Features

### Focus Point Viewer

<img src="docs/images/ReadMe 2.jpg" alt="Focus Point Viewer" style="width:1000px;"/>

The Focus Point Viewer displays the selected photograph together with autofocus information recorded by the camera.

Depending on camera support, the viewer can display:

- Active AF point
- User-selected AF point or AF area
- Inactive AF points
- Detected faces
- Detected subjects
- Crop mode

The exact information available depends on the camera model and the metadata recorded for the image.

For a complete explanation of the different markers and their meaning, see the [User Manual](docs/Focus-Points.md#photo-view).


### Metadata Viewer

The integrated [Metadata Viewer](docs/Focus-Points.md#23-metadata-viewer) provides access to camera metadata that is not normally available in Lightroom Classic.

It reads metadata directly from the original image file, including manufacturer-specific fields that Lightroom Classic does not normally expose.

Features include:

- Live search
- Filtering by tag name or value
- Metadata group display
- Direct access to EXIF, XMP, and camera-specific metadata

The Metadata Viewer is particularly useful when analyzing camera behavior, comparing photographs, or exploring newly supported camera models.


### Straighten Images

Many modern cameras record their roll angle when a photograph is taken.

Focus Points can use this information to [automatically straighten one or more selected photographs](docs/Focus-Points.md#24-straighten-images) by applying the corresponding crop angle in Lightroom Classic.

This is particularly useful when reviewing action, wildlife, or sports photography where manually straightening a large number of images would be time-consuming.

The Focus Point Viewer also provides [interactive straightening](docs/Focus-Points.md#straightening-control), allowing you to preview the result immediately and undo the adjustment if required.

Availability depends on camera support for roll-angle metadata. See the [compatibility section](docs/Compatibility.md#cameras-that-support-straighten-images) for supported camera models.

<br>

## Contributing and Support

Bug reports and feature requests are always welcome. If you discover a camera that is not yet supported or notice incorrect autofocus information, please open a GitHub issue or start a GitHub discussion.

Camera support has grown over many years thanks to photographs and metadata provided by users around the world.

Every contribution helps improve support for future releases.

If you prefer not to use GitHub, you can reach me by email at [focuspoints.plugin@gmail.com](mailto:focuspoints.plugin@gmail.com).

<br>

## Enjoying Focus Points?

If Focus Points has become a useful part of your Lightroom workflow and you'd like to support its continued development, bug fixes, and future improvements, you can buy me a coffee on <img src="focuspoints.lrplugin/assets/icons/kofi.png" alt="kofi" style="width:16px;"/> [Ko-fi](https://ko-fi.com/focuspoints). Your support is always appreciated, but never expected. 

<br>

## Acknowledgements

Focus Points began as the open-source project created by **Whizzbang Inc.**

Since then it has evolved through contributions from many members of the Lightroom community.

Special thanks go to **Phil Harvey**, creator of **[ExifTool](https://exiftool.org/)**. Without ExifTool, much of the camera-specific metadata displayed by Focus Points would not be accessible.

Special thanks also go to **[John R. Ellis](https://johnrellis.com/)** for providing the algorithm used to preserve aspect ratio while rotating photographs—functionality available in Lightroom itself but not exposed through the Lightroom SDK. 

John is an experienced Lightroom SDK developer and the creator [of numerous Lightroom plugins](https://johnrellis.com/lightroom/allplugins.htm), including the Debugging Toolkit, which has been an invaluable resource throughout the development of Focus Points.

A full list of contributors to this project can be found on the [project's GitHub Contributors page](https://github.com/FocusPointsLrC/Focus-Points/graphs/contributors).

<br>

## License

Original work © Whizzbang Inc  
Ongoing maintenance and modifications © 2026 Karsten Gieselmann

Licensed under the Apache License, Version 2.0 (the "License");  
This plugin contains code from AutoHotkey (GPLv2).  
See the accompanying LICENSE files for details
