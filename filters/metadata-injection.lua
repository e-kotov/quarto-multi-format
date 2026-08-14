local stringify = (require 'pandoc.utils').stringify

local function get_string(val)
  if val == nil then return "" end
  return stringify(val)
end

local function extract_author_name(author)
  if type(author) == 'string' then
    return author
  end
  if type(author) ~= 'table' then
    return stringify(author)
  end

  if author.name and type(author.name) == 'table' and author.name.literal then
    return stringify(author.name.literal)
  end

  if author.literal then
    return stringify(author.literal)
  end

  if author.name and type(author.name) == 'string' then
    return author.name
  end

  if author.given and author.family then
    return stringify(author.given) .. " " .. stringify(author.family)
  end

  if author.name and type(author.name) == 'table' and author.name.given and author.name.family then
    return stringify(author.name.given) .. " " .. stringify(author.name.family)
  end

  if author.name then
    return stringify(author.name)
  end

  return stringify(author)
end

function Pandoc(doc)
  -- ONLY run this filter when rendering for DOCX format.
  -- Typst, HTML, and Markdown handle metadata layout natively.
  if FORMAT ~= "docx" then
    return doc
  end

  local metadata = doc.meta
  local content = {}

  -- 1. Index all defined affiliations in metadata.affiliations
  local affil_list = {}
  local id_to_index = {}

  if metadata['affiliations'] then
    for i, aff in ipairs(metadata['affiliations']) do
      local id = get_string(aff.id)
      local name = get_string(aff.name or aff)
      local city = get_string(aff.city)
      local country = get_string(aff.country)

      local full_text = name
      if city ~= "" then full_text = full_text .. ", " .. city end
      if country ~= "" then full_text = full_text .. ", " .. country end

      if id == "" then id = "aff_" .. tostring(i) end

      if not id_to_index[id] then
        table.insert(affil_list, { id = id, text = full_text })
        id_to_index[id] = #affil_list
      end
    end
  end

  -- Helper to get affiliation indices for an author
  local function get_author_affil_indices(author)
    local indices = {}
    if not author or type(author) ~= 'table' or not author.affiliations then
      return indices
    end

    local affs = author.affiliations
    if type(affs) == 'table' then
      for _, aff in ipairs(affs) do
        local ref_id = ""
        if type(aff) == 'table' then
          ref_id = get_string(aff.ref or aff.id or aff.name or aff)
        else
          ref_id = get_string(aff)
        end

        local idx = id_to_index[ref_id]
        if idx then
          table.insert(indices, idx)
        elseif ref_id ~= "" then
          table.insert(affil_list, { id = ref_id, text = ref_id })
          id_to_index[ref_id] = #affil_list
          table.insert(indices, #affil_list)
        end
      end
    end

    return indices
  end

  -- 2. Build Authors Line with Superscripts
  local author_inlines = {}
  if metadata['authors'] then
    for i, author in ipairs(metadata['authors']) do
      local name_text = extract_author_name(author)
      if name_text ~= "" then
        -- Strong author name
        table.insert(author_inlines, pandoc.Strong({pandoc.Str(name_text)}))

        -- Check affiliation indices
        local indices = get_author_affil_indices(author)
        if #indices > 0 then
          local idx_str = table.concat(indices, ",")
          table.insert(author_inlines, pandoc.Superscript({pandoc.Str(idx_str)}))
        end

        -- Add comma separator between authors
        if i < #metadata['authors'] then
          table.insert(author_inlines, pandoc.Str(", "))
        end
      end
    end
  end

  if #author_inlines > 0 then
    table.insert(content, pandoc.Para(author_inlines))
  end

  -- 3. Build Affiliations Block (Each on a new line/paragraph)
  if #affil_list > 0 then
    for i, aff in ipairs(affil_list) do
      local affil_inlines = {
        pandoc.Superscript({pandoc.Str(tostring(i))}),
        pandoc.Str(" " .. aff.text)
      }
      table.insert(content, pandoc.Para(affil_inlines))
    end
  end

  -- 4. Build Contact Email(s)
  local emails = {}
  if metadata['authors'] then
    for _, author in ipairs(metadata['authors']) do
      if type(author) == 'table' and author.email then
        local email_str = get_string(author.email)
        if email_str ~= "" then
          table.insert(emails, pandoc.Str(email_str))
        end
      end
    end
  end

  if #emails > 0 then
    local email_para = {pandoc.Emph({pandoc.Str("Email: ")})}
    for i, em in ipairs(emails) do
      table.insert(email_para, em)
      if i < #emails then
        table.insert(email_para, pandoc.Str(", "))
      end
    end
    table.insert(content, pandoc.Para(email_para))
  end

  -- Prepend generated author metadata blocks to the top of the Word document
  for i = #content, 1, -1 do
    table.insert(doc.blocks, 1, content[i])
  end

  -- Suppress default Pandoc/Quarto author title block generation in DOCX
  doc.meta.author = nil
  doc.meta.authors = nil
  doc.meta.by_author = nil

  return doc
end
