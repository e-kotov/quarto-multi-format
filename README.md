# Quarto Multi-Format Academic Publishing Template

[![Quarto](https://img.shields.io/badge/Quarto-1.4+-blue.svg)](https://quarto.org)
[![Typst](https://img.shields.io/badge/Typst-0.11+-239dad.svg)](https://typst.app)
[![License: CC0-1.0](https://img.shields.io/badge/License-CC0_1.0-lightgrey.svg)](LICENSE)

A minimal, educational template repository for single-source academic publishing using [Quarto](https://quarto.org). 

This template demonstrates how to write a scientific paper or book chapter in a single Markdown file (`paper.qmd`) and compile it simultaneously into **PDF**, **Microsoft Word (DOCX)**, **HTML**, and **GitHub-Flavored Markdown (GFM)** outputs.

---

## 📐 Target Format Specification

This template implements the **Edward Elgar / Academic Press Book Chapter Format** (also known as standard **Royal Octavo / B5 Trim Size**: `169 mm × 244 mm`).

Many major academic publishers (including Edward Elgar, Routledge, Springer, and Elsevier) require chapters formatted to specific page geometries and submission specs. This repository pre-configures these settings:

| Output Target | File | Technology / Engine | Layout & Features |
|:---|:---|:---|:---|
| **Typst PDF** | `paper.pdf` | [Typst](https://typst.app) + `custom.typ` | 169×244mm trim size, clean serif typography, author grid, abstract styling |
| **Microsoft Word** | `paper.docx` | Pandoc + `reference-doc.docx` | Publisher-styled DOCX with Lua filter metadata injection |
| **Web Page** | `paper.html` | Quarto HTML Engine | Standalone, responsive web format with TOC and MathJax |
| **GitHub Markdown** | `paper.md` | Pandoc GFM Writer | Plain markdown preview suitable for preprints and git hosting |

---

## ⚡ Features & Lua Filters

### 1. Live Word Count & Budget Tracking (`filters/wordcount.lua`)
Academic book chapters strictly enforce word limits (e.g., 5,000–7,500 words). Standard word counters fail on academic texts because inline citations and reference lists are handled inconsistently.

The included `filters/wordcount.lua` filter:
- Runs Pandoc's `citeproc` engine internally.
- Accurately counts main body text words separately from reference list words.
- Replaces macros in your text dynamically:
  - `WC_MAIN`: Main body word count
  - `WC_REFS`: Bibliography/reference word count
  - `WC_TOTAL`: Combined total word count
  - `WC_REM`: Remaining word limit budget (against `max_words: 7500` or custom limit)

```markdown
*Word count: WC_MAIN words (main text) + WC_REFS words (references) = WC_TOTAL words (total)*
*Remaining budget: WC_REM words out of 7500*
```

### 2. Word / DOCX Metadata Injection (`filters/metadata-injection.lua`)
Standard Pandoc DOCX export often drops formatted author names, affiliations, and emails. The `filters/metadata-injection.lua` filter intercepts the document AST during DOCX compilation and injects structured author blocks directly into the top of the Word document.

### 3. Bibliography & Citation Management
Supports native BibTeX references (`references.bib`) styled using CSL files (e.g., `apa-6th-edition.csl`).

---

## 📁 Repository Structure

```
quarto-multi-format/
├── paper.qmd                       # Main source manuscript (minimal boilerplate)
├── custom.typ                      # Typst template (169x244mm book chapter geometry)
├── reference-doc.docx              # Microsoft Word reference style document
├── references.bib                  # BibTeX bibliography database
├── apa-6th-edition.csl             # Citation Style Language (CSL) file (Zotero repo)
├── filters/
│   ├── wordcount.lua               # Lua filter for live word count & budget tracking
│   └── metadata-injection.lua      # Lua filter for formatting DOCX author headers
├── figures/
│   └── sample_diagram.svg          # Sample vector diagram for figure cross-referencing
├── Makefile                        # Build automation Makefile
├── render.sh                       # Shell script wrapper for rendering
├── .gitignore                      # Git ignore rules for generated artifacts
├── LICENSE                         # CC0 1.0 Universal License
└── README.md                       # Repository documentation
```

---

## 🛠️ Prerequisites & Installation

To render all formats, ensure you have installed:

1. **Quarto CLI** (v1.4 or newer):  
   Download from [quarto.org](https://quarto.org/docs/get-started/) or via Homebrew on macOS:
   ```bash
   brew install quarto
   ```

2. **Typst Compiler**:  
   Install via Homebrew or package manager:
   ```bash
   brew install typst
   ```

3. *(Optional)* **Pandoc**:  
   Quarto includes Pandoc automatically, but standalone Pandoc is useful for manual conversions.

---

## 🚀 Quickstart Guide

### 1. Clone or Copy the Repository
```bash
git clone https://github.com/your-username/quarto-multi-format.git
cd quarto-multi-format
```

### 2. Render All Output Formats
Run the single Quarto render command:
```bash
quarto render paper.qmd
```
Or use the included `render.sh` script:
```bash
./render.sh
```
Or use `make`:
```bash
make all
```

This will produce:
- `paper.pdf`
- `paper.docx`
- `paper.html`
- `paper.md`

### 3. Render Specific Formats
```bash
# Render PDF only
quarto render paper.qmd --to typst

# Render DOCX only
quarto render paper.qmd --to docx

# Render HTML only
quarto render paper.qmd --to html
```

---

## 🎨 Customization Guide

### Changing Author & Affiliation Details
Edit the YAML frontmatter at the top of `paper.qmd`:
```yaml
authors:
  - name: Jane Doe
    email: jane.doe@example.edu
    orcid: 0000-0000-0000-0000
    affiliations:
      - ref: uni_a

affiliations:
  - id: uni_a
    name: Department of Spatial Analytics, Example University
    city: Cityville
    country: Country A
```

### Adjusting Word Limit Budget
In `paper.qmd`, change the `max_words` parameter:
```yaml
max_words: 6000
```
The `wordcount.lua` filter will automatically recalculate remaining words against `6000`.

### Modifying Page Dimensions for Typst PDF
If your publisher requires A4, US Letter, or different trim sizes, update `custom.typ`:
```typst
set page(
  width: 169mm,   // Change width as needed
  height: 244mm,  // Change height as needed
  margin: margin,
  numbering: pagenumbering,
)
```

---

## 📄 Attributions & License

- **Template Files, Scripts, & Configuration**: Dedicated to the public domain under the [CC0 1.0 Universal Public Domain Dedication](LICENSE). You may copy, modify, distribute, and build upon the template code, Typst styles, Lua filters, and scripts without restriction.
- **Citation Style Language (`apa-6th-edition.csl`)**: Sourced from the official [Zotero / Citation Style Language (CSL) Style Repository](http://www.zotero.org/styles/apa-6th-edition) ([GitHub: citation-style-language/styles](https://github.com/citation-style-language/styles)). Created by Simon Kornblith, Brenton M. Wiernik, Bruce D'Arcus, Curtis M. Humphrey, Richard Karnesky, and Sebastian Karcher. Licensed under [Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)](http://creativecommons.org/licenses/by-sa/3.0/).
