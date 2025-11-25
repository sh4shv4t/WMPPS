# Wildlife Monitoring and Poaching Prevention System (WMPPS)
## Software Requirements Specification (SRS) - LaTeX Documentation

This directory contains the IEEE 830-compliant Software Requirements Specification document in LaTeX format.

## Document Structure

```
SRS/
├── main.tex                          # Main LaTeX document
├── chapters/                         # Modular chapter files
│   ├── 01_introduction.tex          # Introduction and document purpose
│   ├── 02_overall_description.tex   # System overview and context
│   ├── 03_specific_requirements.tex # Functional requirements and use cases
│   ├── 04_non_functional_requirements.tex # Performance, security, quality
│   ├── 05_other_requirements.tex    # Additional requirements
│   ├── appendix_a_data_dictionary.tex # Data dictionary
│   └── appendix_b_group_log.tex     # Project log and activities
├── README.md                         # This file
└── Makefile                          # Build automation
```

## Compilation Instructions

### Prerequisites

You need a LaTeX distribution installed:

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get update
sudo apt-get install texlive-latex-extra texlive-fonts-recommended
```

**macOS:**
```bash
brew install --cask mactex
```

**Windows:**
- Install MiKTeX from https://miktex.org/download
- Or install TeX Live from https://www.tug.org/texlive/

### Method 1: Using Make (Recommended)

```bash
# Navigate to SRS directory
cd /home/krrish/Desktop/Project/SDL/SRS

# Compile the document
make

# Clean auxiliary files
make clean

# Clean everything including PDF
make distclean
```

### Method 2: Manual Compilation

```bash
# Navigate to SRS directory
cd /home/krrish/Desktop/Project/SDL/SRS

# Compile (run twice for table of contents and cross-references)
pdflatex main.tex
pdflatex main.tex

# Clean auxiliary files
rm -f *.aux *.log *.out *.toc *.lof *.lot
```

### Method 3: Using LaTeX IDE

Open `main.tex` in your preferred LaTeX editor:
- **TeXstudio:** https://www.texstudio.org/
- **Overleaf:** Upload all files to Overleaf (online)
- **VSCode:** With LaTeX Workshop extension

## Output

After successful compilation, you will have:
- `main.pdf` - The complete SRS document (100+ pages)

## Document Contents

### 1. Introduction
- Document purpose and scope
- Intended audience
- Definitions and acronyms
- Document conventions
- References

### 2. Overall Description
- Product overview and context
- System functionality
- Design constraints
- Assumptions and dependencies

### 3. Specific Requirements
- External interface requirements (UI, hardware, software)
- Functional requirements (40+ requirements)
- Use case model with detailed specifications
- User interaction workflows

### 4. Non-functional Requirements
- Performance requirements
- Security requirements
- Software quality attributes (reliability, usability, maintainability)
- Compliance requirements

### 5. Other Requirements
- Legal and licensing
- Environmental requirements
- Internationalization
- Accessibility
- Training and deployment

### Appendices
- **Appendix A:** Comprehensive data dictionary
- **Appendix B:** Group log and project documentation

## Features

- ✅ IEEE 830-1998 compliant structure
- ✅ Professional formatting with proper margins and spacing
- ✅ Automatic table of contents generation
- ✅ Hyperlinked cross-references
- ✅ Consistent typography and styling
- ✅ Long tables spanning multiple pages
- ✅ Comprehensive requirements coverage
- ✅ Detailed use case specifications

## Troubleshooting

**Issue:** `! LaTeX Error: File 'longtable.sty' not found`
**Solution:** Install additional LaTeX packages:
```bash
sudo apt-get install texlive-latex-extra
```

**Issue:** Table of contents not showing
**Solution:** Run `pdflatex main.tex` twice to generate references

**Issue:** Compilation errors
**Solution:** Check the `.log` file for detailed error messages

## Credits

**Project:** Wildlife Monitoring and Poaching Prevention System (WMPPS)
**Team:** SDL Project Team
**Course:** Software Development Life Cycle (SDL)
**Date:** October 2025

## License

This documentation is part of an academic project for the SDL course.

## Contact

For questions or issues with this documentation, please refer to the project README or contact the development team.

