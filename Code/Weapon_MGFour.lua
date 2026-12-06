-- JAZZ-WEAPON-MG-FOUR-001: optic-state inventory icons; no global wrapper.
local function update_icon(w, id)
 local optic=(w.components or empty_table).Scope
 local installed=optic and optic~=""
 local suffix=id=="MG4" and (installed and "" or "_Iron") or (installed and "_Scope" or "")
 w.Icon="Mod/e6L4ECj/WeaponIcons/"..id..suffix..".png"
end
for id, cls in pairs({MG4=MG4,MG5=MG5}) do
 local weapon_id=id
 function cls:Setcomponents(components)
  self.components=components or {}
  update_icon(self,weapon_id)
 end
 function cls:SetWeaponComponent(slot,component,is_init)
  FirearmBase.SetWeaponComponent(self,slot,component,is_init)
  update_icon(self,weapon_id)
  if not is_init and not rawget(self,"is_clone") and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
 end
 function cls:UpdateVisualObj(vis)
  update_icon(self,weapon_id)
  FirearmBase.UpdateVisualObj(self,vis)
 end
end
