#!/bin/bash

# Resume Insights Backend - Setup and Run Script
# This script automates the installation and running of the Resume Insights Backend

echo "========================================="
echo "  Resume Insights Backend Setup"
echo "========================================="
echo ""

# Colors for better output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Check if Python 3 is installed
print_info "Checking Python installation..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
    print_success "Python found: $PYTHON_VERSION"
else
    print_error "Python 3 is not installed. Please install Python 3.7+ first."
    exit 1
fi

# Check if pip is installed
print_info "Checking pip installation..."
if command -v pip3 &> /dev/null || command -v pip &> /dev/null; then
    print_success "pip found"
    PIP_CMD=$(command -v pip3 || command -v pip)
else
    print_error "pip is not installed. Please install pip first."
    exit 1
fi

# Check if virtual environment exists
if [ -d "venv" ]; then
    print_info "Virtual environment found"
    USE_VENV=true
else
    print_warning "No virtual environment found. Using system Python."
    USE_VENV=false
fi

# Activate virtual environment if it exists
if [ "$USE_VENV" = true ]; then
    print_info "Activating virtual environment..."
    source venv/bin/activate
    print_success "Virtual environment activated"
fi

# Install/Upgrade dependencies
print_info "Installing/updating dependencies..."
print_info "This may take a few minutes..."

if $PIP_CMD install -q -r requirements.txt; then
    print_success "Dependencies installed successfully"
else
    print_error "Failed to install dependencies"
    print_info "Trying with verbose output..."
    $PIP_CMD install -r requirements.txt
    exit 1
fi

# Check if spaCy model is installed
print_info "Checking spaCy model installation..."
if python3 -c "import spacy; nlp = spacy.load('en_core_web_sm')" 2>/dev/null; then
    print_success "spaCy model 'en_core_web_sm' is installed"
else
    print_warning "spaCy model not found. This should have been installed via requirements.txt"
fi

# Clear terminal for clean output
clear

echo ""
echo "========================================="
echo "  🚀 Starting Resume Insights Backend"
echo "========================================="
echo ""
print_info "Server URL: http://127.0.0.1:8000"
print_info "API Docs: http://127.0.0.1:8000/docs"
print_info "Alternative Docs: http://127.0.0.1:8000/redoc"
echo ""
print_warning "Press CTRL+C to stop the server"
echo ""
echo "========================================="
echo ""

# Run the server
uvicorn main:app --host 127.0.0.1 --port 8000 --reload

