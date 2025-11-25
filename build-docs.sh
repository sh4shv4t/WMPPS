#!/bin/bash

# Build Documentation Script for WMPPS
# This script compiles the markdown documentation into various formats

set -e  # Exit on error

echo "========================================"
echo "WMPPS Documentation Build Script"
echo "========================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to print status
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check for Python
if ! command_exists python3; then
    print_error "Python 3 is not installed. Please install Python 3."
    exit 1
fi
print_status "Python 3 found"

# Check if virtual environment exists
if [ ! -d "venv-docs" ]; then
    print_warning "Virtual environment not found. Creating one..."
    python3 -m venv venv-docs
    print_status "Virtual environment created"
fi

# Activate virtual environment
print_status "Activating virtual environment..."
source venv-docs/bin/activate

# Install/upgrade dependencies
print_status "Installing documentation dependencies..."
pip install --upgrade pip -q
pip install -r docs-requirements.txt -q
print_status "Dependencies installed"

# Create necessary directories
mkdir -p docs/stylesheets
mkdir -p docs/javascripts

# Create custom CSS if it doesn't exist
if [ ! -f "docs/stylesheets/extra.css" ]; then
    cat > docs/stylesheets/extra.css << 'EOF'
/* Custom styles for WMPPS Documentation */

:root {
    --md-primary-fg-color: #2e7d32;
    --md-accent-fg-color: #8bc34a;
}

/* Better code block styling */
.highlight {
    border-radius: 0.2rem;
}

/* PlantUML diagram styling */
img[src*="plantuml"] {
    max-width: 100%;
    height: auto;
    border: 1px solid #e0e0e0;
    border-radius: 4px;
    padding: 10px;
    background: white;
}

/* Table styling */
table {
    border-collapse: collapse;
    width: 100%;
}

table th {
    background-color: #f5f5f5;
    font-weight: 600;
}

/* Print styles */
@media print {
    .md-header, .md-footer, .md-sidebar {
        display: none;
    }
}
EOF
    print_status "Created custom CSS"
fi

# Create MathJax configuration if it doesn't exist
if [ ! -f "docs/javascripts/mathjax.js" ]; then
    cat > docs/javascripts/mathjax.js << 'EOF'
window.MathJax = {
  tex: {
    inlineMath: [["\\(", "\\)"]],
    displayMath: [["\\[", "\\]"]],
    processEscapes: true,
    processEnvironments: true
  },
  options: {
    ignoreHtmlClass: ".*|",
    processHtmlClass: "arithmatex"
  }
};

document$.subscribe(() => {
  MathJax.typesetPromise()
})
EOF
    print_status "Created MathJax configuration"
fi

echo ""
echo "========================================"
echo "Choose build option:"
echo "========================================"
echo "1) Build HTML documentation (MkDocs)"
echo "2) Serve documentation locally (live preview)"
echo "3) Build PDF using Pandoc (all docs)"
echo "4) Build individual PDFs for each section"
echo "5) Build everything (HTML + PDFs)"
echo ""
read -p "Enter your choice (1-5): " choice

case $choice in
    1)
        print_status "Building HTML documentation..."
        mkdocs build
        print_status "Documentation built successfully!"
        echo ""
        echo "Output location: ./site/"
        echo "Open site/index.html in your browser"
        ;;
    2)
        print_status "Starting local documentation server..."
        echo ""
        echo "Documentation will be available at: http://127.0.0.1:8000"
        echo "Press Ctrl+C to stop the server"
        echo ""
        mkdocs serve
        ;;
    3)
        # Check for Pandoc
        if ! command_exists pandoc; then
            print_error "Pandoc is not installed. Please install Pandoc:"
            echo "Ubuntu/Debian: sudo apt-get install pandoc"
            echo "macOS: brew install pandoc"
            exit 1
        fi
        
        print_status "Building comprehensive PDF..."
        mkdir -p output/pdf
        
        pandoc documentation/**/*.md \
            --from markdown \
            --to pdf \
            --output output/pdf/WMPPS_Complete_Documentation.pdf \
            --toc \
            --toc-depth=3 \
            --number-sections \
            --highlight-style=tango \
            --pdf-engine=xelatex \
            --metadata title="Wildlife Monitoring and Poaching Prevention System" \
            --metadata subtitle="Complete Documentation" \
            --metadata author="SDL Project Team" \
            --metadata date="$(date +%Y-%m-%d)" \
            -V geometry:margin=1in \
            -V fontsize=11pt \
            -V documentclass=report
        
        print_status "PDF created: output/pdf/WMPPS_Complete_Documentation.pdf"
        ;;
    4)
        if ! command_exists pandoc; then
            print_error "Pandoc is not installed."
            exit 1
        fi
        
        print_status "Building individual PDFs..."
        mkdir -p output/pdf
        
        # SRS Document
        pandoc documentation/01_SRS/SRS_Document.md \
            -o output/pdf/01_SRS_Document.pdf \
            --toc --number-sections \
            --metadata title="Software Requirements Specification"
        print_status "Created: 01_SRS_Document.pdf"
        
        # Architecture Design
        pandoc documentation/03_Design/Architecture_Design.md \
            -o output/pdf/02_Architecture_Design.pdf \
            --toc --number-sections \
            --metadata title="Architecture Design Document"
        print_status "Created: 02_Architecture_Design.pdf"
        
        # Database Design
        pandoc documentation/03_Design/Database_Design.md \
            -o output/pdf/03_Database_Design.pdf \
            --toc --number-sections \
            --metadata title="Database Design Document"
        print_status "Created: 03_Database_Design.pdf"
        
        print_status "All PDFs created in output/pdf/"
        ;;
    5)
        print_status "Building everything..."
        
        # Build HTML
        mkdocs build
        print_status "HTML documentation built"
        
        # Build PDFs if Pandoc available
        if command_exists pandoc; then
            mkdir -p output/pdf
            pandoc documentation/**/*.md \
                -o output/pdf/WMPPS_Complete_Documentation.pdf \
                --toc --number-sections \
                --metadata title="WMPPS Documentation"
            print_status "PDF documentation built"
        else
            print_warning "Pandoc not found, skipping PDF generation"
        fi
        
        print_status "All documentation built successfully!"
        ;;
    *)
        print_error "Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "========================================"
echo "Build completed successfully!"
echo "========================================"

# Deactivate virtual environment
deactivate 2>/dev/null || true

