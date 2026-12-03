"""Export each layer of the XCF through GIMP 3's Python batch interpreter."""

import os
from pathlib import Path

from gi.repository import Gio, Gimp

image, = Gimp.get_images()
export = Gimp.get_pdb().lookup_procedure("file-png-export")

for layer in image.get_layers():
    # Match GIMP 2's drawable export, which used the layer's own bounds.
    single_layer_image = Gimp.Image.new_with_precision(
        layer.get_width(), layer.get_height(), image.get_base_type(), image.get_precision()
    )
    try:
        copy = Gimp.Layer.new_from_drawable(layer, single_layer_image)
        single_layer_image.insert_layer(copy, None, 0)
        copy.set_offsets(0, 0)
        copy.set_visible(True)

        filename = f"{layer.get_name()}.png"
        config = export.create_config()
        config.set_property("run-mode", Gimp.RunMode.NONINTERACTIVE)
        config.set_property("image", single_layer_image)
        config.set_property("file", Gio.File.new_for_path(str(filename)))
        config.set_property("compression", 9)
        for option in ("bkgd", "offs", "phys", "time", "include-color-profile"):
            config.set_property(option, False)
        result = export.run(config)
        status = result.index(0)
        if status != Gimp.PDBStatusType.SUCCESS:
            raise RuntimeError(f"Could not export {filename.name}: {status}")
    finally:
        single_layer_image.delete()
