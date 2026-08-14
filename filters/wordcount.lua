local stringify = (require 'pandoc.utils').stringify

local function is_quarto_xref(id)
  return id:match("^fig%-")
    or id:match("^tbl%-")
    or id:match("^sec%-")
    or id:match("^eq%-")
    or id:match("^lst%-")
end

-- Helper to check if a word is punctuation-only (except '&')
local function is_punctuation(text)
  if text == "&" then
    return false
  end
  return text:match("^[%p%s]+$") ~= nil
end

function Pandoc(doc)
  -- Determine word count budget limit from metadata or default to 7500
  local max_words = 7500
  if doc.meta['max_words'] then
    local parsed = tonumber(stringify(doc.meta['max_words']))
    if parsed then
      max_words = parsed
    end
  end

  -- 1. Create a dummy document to run citeproc and get accurate counts
  local dummy = pandoc.Pandoc(doc.blocks, doc.meta)
  dummy = dummy:walk({
    Cite = function(el)
      local citations = {}
      for _, citation in ipairs(el.citations) do
        if not is_quarto_xref(citation.id) then
          table.insert(citations, citation)
        end
      end

      if #citations == 0 then
        return pandoc.Span({})
      end

      el.citations = citations
      return el
    end
  })

  local processed = pandoc.utils.citeproc(dummy)

  -- 2. Count words in the processed references div
  local total_refs = 0
  local body = processed:walk({
    Div = function(div)
      if div.identifier == "refs" then
        div:walk({ Str = function(el)
          if not is_punctuation(el.text) then
            total_refs = total_refs + 1
          end
        end })
        return {} -- remove refs before the main-text count
      end
    end
  })

  -- 3. Count words in main body text (excluding placeholder macros)
  local total_main = 0
  local dummy_blocks = pandoc.Pandoc(body.blocks, {})
  dummy_blocks:walk({
    Para = function(p)
      local s = stringify(p)
      if s:find("WC_TOTAL") or s:find("WC_MAIN") or s:find("WC_REFS") or s:find("WC_REM") then
        return {} -- skip counting placeholder paragraph
      end
    end,
    Plain = function(p)
      local s = stringify(p)
      if s:find("WC_TOTAL") or s:find("WC_MAIN") or s:find("WC_REFS") or s:find("WC_REM") then
        return {} -- skip counting placeholder plain block
      end
    end,
    Str = function(el)
      if not is_punctuation(el.text) then
        total_main = total_main + 1
      end
    end
  })

  local total = total_main + total_refs
  local remaining = max_words - total

  -- 4. Substitute placeholders in the original document
  local final_doc = doc:walk({
    Str = function(el)
      local t = el.text
      if t:find("WC_TOTAL") or t:find("WC_MAIN") or t:find("WC_REFS") or t:find("WC_REM") then
        t = t:gsub("WC_TOTAL", tostring(total))
        t = t:gsub("WC_MAIN", tostring(total_main))
        t = t:gsub("WC_REFS", tostring(total_refs))
        t = t:gsub("WC_REM", tostring(remaining))
        return pandoc.Str(t)
      end
    end
  })

  return final_doc
end
