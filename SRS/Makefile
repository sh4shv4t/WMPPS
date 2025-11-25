# Makefile for WMPPS SRS LaTeX Document
# Software Requirements Specification Compilation

# Main document name (without .tex extension)
MAIN = main

# LaTeX compiler
LATEX = pdflatex

# LaTeX compiler flags
LATEXFLAGS = -interaction=nonstopmode -halt-on-error

# Output directory
OUTDIR = .

# Source files
SOURCES = $(MAIN).tex \
	chapters/01_introduction.tex \
	chapters/02_overall_description.tex \
	chapters/03_specific_requirements.tex \
	chapters/04_non_functional_requirements.tex \
	chapters/05_other_requirements.tex \
	chapters/appendix_a_data_dictionary.tex \
	chapters/appendix_b_group_log.tex

# Auxiliary files to clean
AUX_FILES = *.aux *.log *.out *.toc *.lof *.lot *.bbl *.blg *.fls *.fdb_latexmk *.synctex.gz

# Default target
.PHONY: all
all: pdf

# Compile PDF (run twice for cross-references and TOC)
.PHONY: pdf
pdf: $(MAIN).pdf

$(MAIN).pdf: $(SOURCES)
	@echo "Compiling LaTeX document (first pass)..."
	$(LATEX) $(LATEXFLAGS) $(MAIN).tex
	@echo "Compiling LaTeX document (second pass for TOC and references)..."
	$(LATEX) $(LATEXFLAGS) $(MAIN).tex
	@echo "✓ PDF generated successfully: $(MAIN).pdf"

# Clean auxiliary files
.PHONY: clean
clean:
	@echo "Cleaning auxiliary files..."
	@rm -f $(AUX_FILES)
	@rm -f chapters/*.aux
	@echo "✓ Cleaned auxiliary files"

# Clean everything including PDF
.PHONY: distclean
distclean: clean
	@echo "Cleaning PDF output..."
	@rm -f $(MAIN).pdf
	@echo "✓ Cleaned all generated files"

# View PDF (opens in default PDF viewer)
.PHONY: view
view: pdf
	@echo "Opening PDF..."
	@if command -v xdg-open > /dev/null; then \
		xdg-open $(MAIN).pdf; \
	elif command -v open > /dev/null; then \
		open $(MAIN).pdf; \
	elif command -v evince > /dev/null; then \
		evince $(MAIN).pdf & \
	else \
		echo "Please open $(MAIN).pdf manually"; \
	fi

# Continuous compilation (recompile on file changes)
# Requires: inotify-tools (install with: sudo apt-get install inotify-tools)
.PHONY: watch
watch:
	@echo "Watching for changes... (Press Ctrl+C to stop)"
	@while true; do \
		inotifywait -e modify $(SOURCES) 2>/dev/null; \
		make pdf; \
	done

# Display help
.PHONY: help
help:
	@echo "WMPPS SRS LaTeX Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  make          - Compile the PDF document (default)"
	@echo "  make pdf      - Compile the PDF document"
	@echo "  make clean    - Remove auxiliary files (.aux, .log, etc.)"
	@echo "  make distclean - Remove all generated files including PDF"
	@echo "  make view     - Compile and open PDF in viewer"
	@echo "  make watch    - Continuous compilation on file changes"
	@echo "  make help     - Display this help message"
	@echo ""
	@echo "Output: $(MAIN).pdf"

# Check if pdflatex is installed
.PHONY: check
check:
	@echo "Checking for LaTeX installation..."
	@command -v pdflatex >/dev/null 2>&1 || { \
		echo "Error: pdflatex not found. Please install LaTeX:"; \
		echo "  Ubuntu/Debian: sudo apt-get install texlive-latex-extra"; \
		echo "  macOS: brew install --cask mactex"; \
		echo "  Windows: Install MiKTeX from https://miktex.org/"; \
		exit 1; \
	}
	@echo "✓ pdflatex found: $$(pdflatex --version | head -1)"
	@echo "✓ LaTeX installation OK"

# Quick build (single pass, for draft checking)
.PHONY: draft
draft:
	@echo "Quick draft compilation..."
	$(LATEX) $(LATEXFLAGS) $(MAIN).tex
	@echo "✓ Draft PDF generated"

