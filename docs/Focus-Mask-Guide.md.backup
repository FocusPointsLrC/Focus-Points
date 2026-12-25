# Focus Mask Guide

*Applies to Focus Points V4 PRE M2.*

Focus Mask adds a colored overlay to show where the photo has strong local detail. For example, on a portrait it can help you see whether the eye, the hair, or the background shows the strongest detail. You can also display the camera's focus point markers for comparison.

## Try it on a photo

1. Select a photo in Lightroom Classic and choose **File → Plug-in Extras → Show Focus Point**.
2. Click **Focus Mask** in the viewer. You can also press **M** when the viewer has keyboard focus.<br><br>
   <a href="images/Focus Mask 1.jpg" target="_blank">
    <img src="images/Focus Mask 1.jpg" alt="Focus Point Viewer with the Focus Mask button visible" style="width: 1000px;"/>
  </a>
3. Wait for the overlay to appear. Start with **Standard** quality and **Sensitivity** set to **5**. Toggle **Show Mask** to compare the overlay with the underlying photo.

   <a href="images/Focus Mask 2.jpg" target="_blank">
     <img src="images/Focus Mask 2.jpg" alt="Focus Mask window showing the colored overlay and its controls" style="width: 1000px;"/>
   </a>

When you open Focus Mask, Lightroom prepares a temporary JPEG with the photo's current edits. The plugin analyzes that image without modifying your photo or its Lightroom settings.

The Focus Masks opens in an independent window, so you can return to the Focus Point Viewer, choose another photo and open another Focus Mask window to compare the sharpness of two photos sidy by side.


## Read the overlay

The mask responds to edges and texture in the rendered photo. A sharply focused smooth surface can show little color, while a bright edge, sharpening, or noise can produce a strong response. Use the overlay as a guide when comparing areas of the same photo. It cannot determine the exact focus plane or confirm autofocus accuracy.

Turn on **Show Focus Points** to add the AF markers from Focus Point Viewer. You can display the markers and the mask independently. The markers depend on camera metadata and your marker settings. If no usable markers are available for the photo, **Show Focus Points** is unavailable and the mask can still be used. Lightroom's **Upright** and perspective adjustments can affect marker alignment.

   <a href="images/Focus Mask 3.jpg" target="_blank">
     <img src="images/Focus Mask 3.jpg" alt="Focus Mask overlay and a camera AF marker shown together on the same photo" style="width: 1000px;"/>
   </a>

## Adjust the view

| Control | What it changes |
| --- | --- |
| **Sensitivity** | How much detail the mask highlights. Lower it if too much of the image is covered. Raise it when you want to see weaker detail. Give the overlay a moment to update after moving the slider. |
| **Color** and **Opacity** | How the overlay looks. Choose a color that stands out against your subject and lower the opacity if it obscures the detail you want to inspect. |
| **Quality** | The resolution used for analysis. **Standard** is a good starting point. **High** uses up to twice the Standard width and height. **Max** uses the full Lightroom export. Higher quality can reveal finer detail and takes more time and memory. |
| **Window size** | How large the photo is shown. Use the control above the image. Resizing the window keeps the analysis resolution unchanged. |

## Set your defaults

In the plug-in settings, open **Focus Mask** to set the default quality, sensitivity, color, and opacity. You can also choose a display as the window size reference and set the opening window size.

Turn on **Retain Dialog Changes** if you want new Focus Mask windows to reuse your last quality, sensitivity, color, opacity, and **Show Focus Points** setting. **Show Mask** starts on each time. **Reset to Default** restores the configured overlay settings, turns the mask on, and hides the AF markers.

## Availability and feedback

Focus Mask is available on Windows with the bundled processor. On macOS it requires an **Apple Silicon Mac with macOS 14 or later**. If the **Focus Mask** button is unavailable, check its tooltip for the reason.

If you report an unexpected result, please include your Focus Points, Lightroom Classic, and operating system versions, along with the quality and sensitivity you used. A screenshot is helpful when the issue concerns the overlay or marker alignment. For a processing error, see [how to create a debug log](Focus-Points.md#how-to-create-a-debug-log-file).
