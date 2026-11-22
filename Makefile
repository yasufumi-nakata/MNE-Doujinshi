files = files/introduction.md \
  files/review.md \
  files/experiment.md \
  files/photosensor.md \
  files/install-hardware.md \
  files/install-os.md \
  files/install-jupyter.md \
  files/install-cuda.md \
  files/install-git.md \
  files/install-maxfilter.md \
  files/install-freesurfer.md \
  files/install-mne.md \
  files/freesurfer.md \
  files/install-mricron.md \
  files/before-mne.md \
  files/install-jupyter-omajinai.md \
  files/mne-readdata.md \
  files/mne-preprocessing.md \
  files/mne-plot.md \
  files/mne-wavelet.md \
  files/mne-shukei.md \
  files/mne-connectivity.md \
  files/mne-source.md \
  files/math-wavelet.md \
  files/math-hilbert.md \
  files/math-connectivity.md \
  files/math-mne.md \
  files/math-inverse.md \
  files/graph.md \
  files/speedup-python.md \
  files/books.md \
  files/python-tips.md \
  files/pitfall.md \
  files/atogaki.md

outfile = out.pdf
twoside = twoside.pdf
html = out.html

open_cmd = $(shell if command -v xdg-open >/dev/null 2>&1; then echo xdg-open; else echo open; fi)

detect_font = $(strip $(shell sh -c '\
if command -v fc-list >/dev/null 2>&1; then \
  for f in $(1); do \
    if fc-list : family | grep -Fqi "$$f"; then \
      echo "$$f"; \
      exit 0; \
    fi; \
  done; \
fi'))

serif_font_candidates = "Noto Serif CJK JP" "Noto Serif CJK" "IPAexMincho" "Hiragino Mincho ProN" "Hiragino Mincho Pro" "Yu Mincho" "HaranoAjiMincho-Regular"
cjk_font_candidates = "Noto Sans CJK JP" "Noto Sans CJK" "IPAexGothic" "Hiragino Sans" "Yu Gothic" "HaranoAjiGothic-Regular"

MAINFONT ?= $(call detect_font,$(serif_font_candidates))
CJKMAINFONT ?= $(call detect_font,$(cjk_font_candidates))

mainfont_option = $(if $(MAINFONT),-V mainfont="$(MAINFONT)",)
cjkmainfont_option = $(if $(CJKMAINFONT),-V CJKmainfont="$(CJKMAINFONT)",)

latex_twoside = -V documentclass=ltjarticle \
  -V geometry:left=3cm \
  -V geometry:right=1cm \
  -V geometry:twoside#

latex = -V documentclass=ltjarticle \
  -V geometry:left=2cm \
  -V geometry:right=2cm#

markdown_extention = -f markdown+hard_line_breaks+emoji
latex_packages = --listings
writer = --toc \
    --toc-depth=3 \
    -T MNE同人誌 \
    --indented-code-classes=python,bash
writer_pdf = --pdf-engine=lualatex \
    $(mainfont_option) \
    $(cjkmainfont_option)

# Warn (without stopping the build) when a font could not be detected,
# so a later pandoc/lualatex failure is not silent.
define warn_fonts
@if [ -z "$(MAINFONT)" ]; then echo "WARNING: No serif font detected for MAINFONT. If the PDF build fails, set it explicitly, e.g. make MAINFONT=\"Noto Serif CJK JP\"" >&2; fi
@if [ -z "$(CJKMAINFONT)" ]; then echo "WARNING: No CJK font detected for CJKMAINFONT. If the PDF build fails, set it explicitly, e.g. make CJKMAINFONT=\"Noto Sans CJK JP\"" >&2; fi
@if { [ -z "$(MAINFONT)" ] || [ -z "$(CJKMAINFONT)" ]; } && ! command -v fc-list >/dev/null 2>&1; then echo "WARNING: fc-list (fontconfig) was not found, so fonts cannot be detected automatically. Install fontconfig or pass the font names as above." >&2; fi
endef

all: $(files)
	$(warn_fonts)
	pandoc -o $(outfile) $(writer) $(writer_pdf) $(latex_packages) $(latex) $(markdown_extention) $(files)
	$(open_cmd) $(outfile)

twoside:
	$(warn_fonts)
	pandoc -o $(twoside) $(writer) $(writer_pdf) $(latex_packages) $(latex_twoside) $(markdown_extention) $(files)

html: $(files)
	pandoc -o $(html) $(writer) $(markdown_extention) $(files) -c github.css

font-info:
	@echo "MAINFONT=$(MAINFONT)"
	@echo "CJKMAINFONT=$(CJKMAINFONT)"
	$(warn_fonts)
