# Makefile for Quarto Multi-Format Academic Publishing Template

QMD_SOURCE = paper.qmd
RENDER_ENV = unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY

.PHONY: all pdf docx html md clean help

all: pdf docx html md ## Render all output formats (PDF, DOCX, HTML, Markdown)

pdf: ## Render Typst PDF output (169x244mm book format)
	@echo "Rendering Typst PDF..."
	@$(RENDER_ENV) quarto render $(QMD_SOURCE) --to typst

docx: ## Render Microsoft Word DOCX output with metadata injection
	@echo "Rendering Microsoft Word DOCX..."
	@$(RENDER_ENV) quarto render $(QMD_SOURCE) --to docx

html: ## Render standalone interactive HTML output
	@echo "Rendering HTML web document..."
	@$(RENDER_ENV) quarto render $(QMD_SOURCE) --to html

md: ## Render GitHub-Flavored Markdown output
	@echo "Rendering GitHub-Flavored Markdown..."
	@$(RENDER_ENV) quarto render $(QMD_SOURCE) --to gfm

clean: ## Remove generated compilation files and output artifacts
	@echo "Cleaning output files and temporary artifacts..."
	rm -f paper.pdf paper.docx paper.html paper.md paper.typ
	rm -rf paper_files/ .quarto/

help: ## Show help message for Makefile targets
	@echo "Available make targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'
