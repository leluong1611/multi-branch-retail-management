foreach($route in '/Reports/Stock','/Transfers','/Inventory/TopSellers','/Inventory/InTransit','/Inventory/Loyalty','/Reports/Revenue') {
 $page=Visit $sessions.VT02 $route
 $count=[regex]::Matches($page.Content,'<td[ >]').Count
 if($count -lt 1){throw "Empty $route"}
 "$route HTTP $($page.StatusCode) cells=$count"
}
if ((Visit $sessions.VT05 '/Sales/Create').Content -notmatch 'pos-search'){throw 'POS missing'}
'POS PASS'
