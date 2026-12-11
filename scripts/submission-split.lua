-- Splits the manuscript into the two documents a journal submission needs.
-- The part is set with --metadata=part:main or --metadata=part:supplement.
--   main:       everything before the "Supplementary Materials" heading, with
--               figure images removed. Figure titles and notes stay in place;
--               the figures are supplied as separate files.
--   supplement: the Supplementary Materials only, with their own reference list.
-- Runs before citeproc, so each part lists only the references it cites.

local SPLIT_HEADING = "Supplementary Materials"

local function is_split_heading(block)
  return block.t == "Header" and block.level == 1
    and pandoc.utils.stringify(block.content) == SPLIT_HEADING
end

-- True for a paragraph that holds nothing but images (an embedded figure).
local function is_image_only(block)
  if block.t ~= "Para" and block.t ~= "Plain" then return false end
  local has_image = false
  for _, inline in ipairs(block.content) do
    if inline.t == "Image" then
      has_image = true
    -- knitr follows each plot with an empty HTML comment, a RawInline.
    elseif inline.t ~= "Space" and inline.t ~= "SoftBreak" and inline.t ~= "LineBreak"
        and inline.t ~= "RawInline" then
      return false
    end
  end
  return has_image
end

function Pandoc(doc)
  local part = pandoc.utils.stringify(doc.meta.part or "")
  if part ~= "main" and part ~= "supplement" then
    error("submission-split.lua: set --metadata=part:main or part:supplement")
  end

  local split_at
  for i, block in ipairs(doc.blocks) do
    if is_split_heading(block) then split_at = i break end
  end
  if not split_at then error("submission-split.lua: no '" .. SPLIT_HEADING .. "' heading") end

  local kept = pandoc.Blocks({})
  if part == "main" then
    for i = 1, split_at - 1 do kept:insert(doc.blocks[i]) end
    -- Remove figures at any depth (knitted plots sit inside a wrapper block).
    local drop_image = function(block)
      if is_image_only(block) then return {} end
    end
    kept = kept:walk({
      Figure = function() return {} end,
      Para   = drop_image,
      Plain  = drop_image,
    })
    -- Drop the page break that preceded the supplement.
    while #kept > 0 and kept[#kept].t == "RawBlock" do kept:remove(#kept) end
  else
    for i = split_at + 1, #doc.blocks do kept:insert(doc.blocks[i]) end
    kept:insert(pandoc.Header(1, "References", pandoc.Attr("", {"unnumbered"})))
    kept:insert(pandoc.Div({}, pandoc.Attr("refs")))
    doc.meta.subtitle = doc.meta.title
    doc.meta.title = pandoc.Inlines(SPLIT_HEADING)
  end
  doc.blocks = kept
  return doc
end
