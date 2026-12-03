project=neutrality
version=$(shell date +%Y-%m-%d)-$(shell git rev-parse --short HEAD 2>/dev/null || echo "git")
theme_dir=$(CURDIR)/build/theme
gimp_dir=$(CURDIR)/build/gimp
frames_dir=$(CURDIR)/build/frames
archive_out=$(CURDIR)/build/$(project)-$(version).tar.gz
frame_pngs=$(addprefix $(frames_dir)/,Hotspots.png $(addsuffix .png,Frame0 Frame1 Frame2 Frame3 Frame4 Frame5 Frame6 Frame7))
export_script=$(CURDIR)/gimp-scripts/export-layers.py

define make-index-theme
(echo '[Icon Theme]'; \
echo 'Name=$(project)'; \
echo 'Example=default')
endef

default: $(frame_pngs) | check
	rm -rf "$(theme_dir)"
	mkdir -p "$(theme_dir)"
	$(make-index-theme) > "$(theme_dir)/index.theme"
	icon-slicer cursors.xml --output-dir "$(theme_dir)"

check:
	which gimp-console && which gegl && which icon-slicer && which xcursorgen
	gegl --list-all |grep -q ^gegl:long-shadow

$(frame_pngs) &: cursors.xcf gimp-scripts/export-layers.py Makefile
	mkdir -p "$(gimp_dir)" "$(frames_dir)"
	cd "$(frames_dir)" && GIMP3_DIRECTORY="$(gimp_dir)" XDG_DATA_HOME="$(gimp_dir)/data" XDG_CACHE_HOME="$(gimp_dir)/cache" \
	  gimp-console -dnif --batch-interpreter=python-fu-eval --batch=- --quit "$(CURDIR)/cursors.xcf" < "$(export_script)"
	echo "generating shadows..."
	for img in "$$frames_dir"/Frame*.png; do \
	  gegl "$$img" -o "$$img" -- gegl:long-shadow style=fading-fixed-length angle=46.00 length=3.0 midpoint=0.6 'color=rgba(0,0,0,0.7)'; \
	done

archive: $(archive_out)

$(archive_out): theme
	@echo version=$(version)
	tar -C "$(theme_dir)" --owner=1000 --group=1000 --transform="s:^[.]/:$(project)/:" -zcf "$(archive_out)" .

clean:
	rm -rf build

.PHONY: archive check clean frames theme
