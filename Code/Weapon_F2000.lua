-- JAZZ-WEAPON-F2000-001: author-assembled optic housing or tactical upper.
local optic_height = {
 JAZZ_Reflex_Closed=139, JAZZ_Reflex_Eotech=139, JAZZ_Reflex_M68=138,
 JAZZ_CombatScope_2x=141, JAZZ_Scope_6x=139, JAZZ_NightScope=143,
}
local function presentation(w)
 local standard=(w.components or empty_table).Scope=='JAZZ_F2000Scope_Default'
 w.Icon='Mod/e6L4ECj/WeaponIcons/F2000_'..(standard and 'Standard' or 'Tactical')..'.png'
end
function F2000:Setcomponents(c)
 self.components=c or {}
 if not self.components.Scope or self.components.Scope=='' then
  FirearmBase.SetWeaponComponent(self,'Scope','JAZZ_F2000Scope_Default',true)
 end
 presentation(self)
end
function F2000:SetWeaponComponent(slot,id,is_init)
 FirearmBase.SetWeaponComponent(self,slot,id,is_init)
 presentation(self)
 if not is_init and not rawget(self,'is_clone') and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then
  JazzWeaponIcon_ScheduleWeaponDisplayRefresh()
 end
end
function F2000:UpdateVisualObj(vis)
 presentation(self);vis=vis or self.visual_obj
 if not IsValid(vis) or vis.weapon~=self then return end
 FirearmBase.UpdateVisualObj(self,vis)
 local p=vis.parts or empty_table
 if IsValid(p.Magazine) then p.Magazine:SetAttachOffset(point(0,0,0)) end
 if IsValid(p.Mount) then p.Mount:SetAttachOffset(point(0,0,0)) end
 if IsValid(p.Scope) then
  local z=optic_height[(self.components or empty_table).Scope]
  p.Scope:SetAttachOffset(z and point(25,0,z) or point(0,0,0))
 end
end
