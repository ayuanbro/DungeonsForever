local ns = _G.DF_NS or {}
local E = C_EncodingUtil
local function D(b64)
    if type(b64) ~= 'string' then return nil end
    local ok1, bytes = pcall(E.DecodeBase64, b64)
    if not ok1 or type(bytes) ~= 'string' then return nil end
    local ok2, raw = pcall(E.DecompressString, bytes, 1)
    if not ok2 or type(raw) ~= 'string' then return nil end
    local ok3, val = pcall(E.DeserializeCBOR, raw)
    if not ok3 then return nil end
    return val
end
local B = {
  ["GearRareSpawns"] = "eJzllVtIU3Ecx9U8URqUIbm/kI0CkTIzhKhs9Vcyr9lUChJfrOYlhzMvQfayZfPSZDoV75a3WeaYkynbcs2SKAi7vkSPyf7nbNSDBObDIej3P+cYBPqwXv0/nYfP7/L9/v+/33HKo4NCCyd0jWifGTH6CB6nBwmHx3la4aPS1+JhdZOLDnZOx9pmKT4eGD4WGD4aGN5J8Vcifml7CT08xk8VVWNfwtScwcoZDV63iTMOUNhE4c8ifPFDUdzqYhuP5dbI+m/p1rpl7aDPYfc5Gnxa/bJ2iIx0Eb0Boq6sQFTUEcSMouBuHistNKyIx1mHhSIa4jCT8Vl/Uys77Ca2Llrnsq4xOmjbaira+RXhTzxOQX1w+nmcKwqqLqgsrrqmKq6Q15ap5Hl15dcraFgHbe+N2F7uEE2ugNjT0FzkXbVvQe+3NLDdJv+khcLbaVcJiBlBwe08TnwhOXXe48z7rj+gJp3NXIuLNbSw3dNUxDLF4/+KOJRED4+zZUDHOKtFEdz8LNtnJe4eMBmCcqeojlD5b8QMhUMn6y2lDgvFanLLS8tqb6vK1aob8nwNSCmuQsxBKBRyBjGDsjjoZi2MmsRjheCVQuMzzhBnA5jla38CnaHC442N6NxuxBhCQfOuJTjveJxmF9pTs4NTbI/Z6zKQ5zMi1iYzQPcnpHu+IKbfgOuSJfC4IEfKd1Z8PhtwEyjYyeOM9cKKJeFjA/DxHniOsVLdnJzNMAsKucnjzBrJ3vg+4eL/AVFh4hbUfGzrac74BaNw8s46nF0vDDIMxVthGOpYu42d7oIp8HXc8z7rJ3qL1zmPMtb+J2ovrRW+gpj7Mpi2lKvSvknZL4xdid/iJv1GFFUAVPB7aTgzhdHPh2t4LehVe12tsMDIgEeYzKNb78Z2/AB/GBNiemWxYF6W4DiPkyMEozSw4DnTQ6KnaxX+DUjpBjy5FDFTiCmGtfiRen0LxJeIfrKOGdb5AG6Ia55DTEVAi1HpobnLNs3NjRq5R3Ypt3IhAFiWFJjIlzR37aa5icfqHzOuN7IYCDwfgH1KF4VLNpeos3ENFgnO+ElnSCu+jQK/NAyn0mLov1Hj713gOieI3kbMTcRs/gMdC01d",
}
ns.GearRareSpawns = D(B["GearRareSpawns"])
