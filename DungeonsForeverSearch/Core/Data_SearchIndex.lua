local ns = _G.DF_NS or {}
local mk = ns.__SearchMakeBox
if not mk then ns.SearchIndex = {} return end
ns.SearchIndex = mk("SearchIdx", "SearchIndex")
return ns.SearchIndex
