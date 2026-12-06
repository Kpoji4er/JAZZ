-- JAZZ-WEAPON-K98-LAUNCHERS-001: one Gewehr98, separately purchased mounts/optics.
local HIST = "JAZZ_Conversion_Gewehr"
local MODERN = "JAZZ_K98_ModernKit"
local ZF = "JAZZ_K98_ZF39"
local OWN = "JAZZ_K98_ModernScope"
local function compatible(kit, optic)
 return not optic or optic=="" or optic=="JAZZ_IronSight" or (optic==ZF and kit==HIST) or (optic~=ZF and kit==MODERN)
end
local function presentation(w)
 local modern=(w.components or empty_table).Conversion==MODERN
 w.Entity=modern and "JAZZ_K98_Modern" or Gewehr98.Entity
 w.Icon=modern and "Mod/e6L4ECj/WeaponIcons/K98_Modern.png" or Gewehr98.Icon
 local kit=modern and WeaponComponents[MODERN]
 w.DisplayName=kit and kit.DisplayName or Gewehr98.DisplayName
 w.DisplayNamePlural=w.DisplayName
end
function Gewehr98:Setcomponents(c)
 self.components=c or {}
 if not compatible(self.components.Conversion,self.components.Scope) then
  FirearmBase.SetWeaponComponent(self,"Scope","JAZZ_IronSight",true)
 end
 presentation(self)
end
function Gewehr98:SetWeaponComponent(slot,id,is_init)
 if slot=="Scope" and not compatible((self.components or empty_table).Conversion,id) then return false end
 if slot=="Conversion" and not compatible(id,(self.components or empty_table).Scope) then
  FirearmBase.SetWeaponComponent(self,"Scope","JAZZ_IronSight",is_init)
 end
 FirearmBase.SetWeaponComponent(self,slot,id,is_init)
 presentation(self)
 if not is_init and not rawget(self,"is_clone") and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
end
function Gewehr98:UpdateVisualObj(vis)
 presentation(self);vis=vis or self.visual_obj
 if not IsValid(vis) or vis.weapon~=self then return end
 if vis:GetEntity()~=self.Entity then vis:ChangeEntity(self.Entity) end
 FirearmBase.UpdateVisualObj(self,vis)
 -- These custom meshes are authored in the complete weapon's origin frame.
 local scope=(self.components or empty_table).Scope
 if (scope==ZF or scope==OWN) and IsValid((vis.parts or empty_table).Scope) then
  vis:Attach(vis.parts.Scope,vis:GetSpotBeginIndex("Origin"))
  vis.parts.Scope:SetAttachOffset(point(0,0,0))
 end
end
