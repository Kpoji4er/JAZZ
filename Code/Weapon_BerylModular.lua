-- Template expanded by _integrate_sig_beryl.py. No shared-class table mutation.
local family_name="Beryl"
-- Resolve the final class after ClassesBuilt; a captured definition lacks base ancestors.
local function primary_class() return Beryl end
local kits={JAZZ_Beryl_BarrelStandard="Standard",JAZZ_Beryl_BarrelMini="Mini"}
local hosts={Beryl}
-- Local rail crest relative to the exported 150 mm Scope socket; optic origins
-- use the same measured vanilla mounting offsets as the accepted G3 adapters.
local optic_z={JAZZ_Reflex_Aimpoint5000=16,JAZZ_Reflex_Closed=3,JAZZ_Reflex_Open=2,JAZZ_Reflex_Eotech=2,JAZZ_Reflex_M68=2,JAZZ_CombatScope_2x=5,JAZZ_Scope_6x=2,JAZZ_Scope_12x=5}
local function kind(w) return kits[(w.components or empty_table).Barrel] or "Standard" end
local function present(w)
 local primary=primary_class()
 local f=kind(w);local c=w.components or empty_table
 local cls=f=="Sniper" and "SniperRifle" or (f=="Carbine" or f=="Short" or f=="Mini") and "Carbine" or "AssaultRifle"
 local base=cls=="SniperRifle" and SniperRifle or cls=="Carbine" and Carbine or AssaultRifle
 w.object_class,w.WeaponType,w.ImpactForce=cls,base.WeaponType,base.ImpactForce
 local ancestors={};for k,v in pairs(primary.__ancestors) do ancestors[k]=v end
 ancestors.AssaultRifle,ancestors.Carbine,ancestors.SniperRifle=nil,nil,nil;ancestors[cls]=true;w.__ancestors=ancestors
 w.AvailableAttacks=cls=="SniperRifle" and {"SingleShot","JAZZ_JokerShot","JAZZ_Bullseye"}
  or cls=="Carbine" and {"BurstFire","AutoFire","SingleShot","RunAndGun_Carbine","JAZZ_TargetSweep"}
  or {"BurstFire","AutoFire","SingleShot","JAZZ_ManeuverAR","JAZZ_ControllableBurst","JAZZ_LargeAutoFire"}
 w.Entity="JAZZ_"..family_name.."_"..f
 w.WeaponSizeClass=cls=="Carbine" and "Carbine" or "Long"
 local kit=WeaponComponents[c.Barrel];w.DisplayName=kit and kit.DisplayName or primary.DisplayName;w.DisplayNamePlural=w.DisplayName
 local st=family_name=="SIG" and "Standard" or c.Stock=="JAZZ_Beryl_StockFrame" and "Frame" or "Telescopic"
 local hg=c.Under=="JAZZ_Beryl_UnderGL" and "GL" or c.Handguard=="JAZZ_Beryl_HandguardRIS" and "RIS" or "Plain"
 local mag=c.Magazine=="JAZZ_Beryl_MagazineRIS" and "RIS" or "Standard"
 w.Icon="Mod/e6L4ECj/WeaponIcons/"..family_name.."_"..f.."_"..st.."_"..hg.."_"..mag..".png"
end
local function allowed(w,slot,id)
 local f=kind(w);local c=w.components or empty_table;local filled=id and id~=""
 if slot=="Barrel" then
  if not kits[id] then return false end
  local next= kits[id]
  if family_name=="Beryl" and next=="Mini" and (c.Handguard=="JAZZ_Beryl_HandguardRIS" or (c.Bipod or "")~="" or c.Under=="JAZZ_Beryl_UnderGL") then return false end
  if family_name=="Beryl" and next=="Standard" and ((f=="Mini" and (c.Scope or "")~="" and c.Rail~="JAZZ_Beryl_Rail") or (c.Under=="JAZZ_Beryl_UnderGrip" and c.Handguard~="JAZZ_Beryl_HandguardRIS")) then return false end
  if family_name=="SIG" and (next=="Short" or next=="Carbine") and (c.Bipod or "")~="" then return false end
 elseif slot=="Scope" and filled then
  if c.Rail~="JAZZ_"..family_name.."_Rail" and not (family_name=="Beryl" and f=="Mini") then return false end
 elseif slot=="Rail" and not filled and (c.Scope or "")~="" and not (family_name=="Beryl" and f=="Mini") then return false
 elseif slot=="Bipod" and filled then
  if f=="Mini" or f=="Short" or f=="Carbine" or c.Under=="JAZZ_Beryl_UnderGL" then return false end
 elseif family_name=="Beryl" then
  if slot=="Handguard" and id=="JAZZ_Beryl_HandguardRIS" and (f=="Mini" or c.Under=="JAZZ_Beryl_UnderGL") then return false end
  if slot=="Handguard" and id=="JAZZ_Beryl_HandguardPlain" and c.Under=="JAZZ_Beryl_UnderGrip" and f~="Mini" then return false end
  if slot=="Under" and id=="JAZZ_Beryl_UnderGL" and (f=="Mini" or c.Handguard~="JAZZ_Beryl_HandguardPlain" or (c.Bipod or "")~="") then return false end
  if slot=="Under" and id=="JAZZ_Beryl_UnderGrip" and f~="Mini" and c.Handguard~="JAZZ_Beryl_HandguardRIS" then return false end
 end
 return true
end
local function setcomponents(self,c)
 local primary=primary_class()
 self.components=c or {};c=self.components
 if not kits[c.Barrel] then FirearmBase.SetWeaponComponent(self,"Barrel","JAZZ_"..family_name.."_Barrel"..((self.class=="Sig552" or self.class=="Sig552SWAT") and "Short" or "Standard"),true) end
 for _,slot in ipairs(primary.ComponentSlots) do
  local id=c[slot.SlotType]
  if not id or id=="" and slot.DefaultComponent and slot.DefaultComponent~="" then
   if slot.DefaultComponent and slot.DefaultComponent~="" then FirearmBase.SetWeaponComponent(self,slot.SlotType,slot.DefaultComponent,true) end
  elseif not table.find(slot.AvailableComponents,id) then
   FirearmBase.SetWeaponComponent(self,slot.SlotType,slot.DefaultComponent or "",true)
  end
 end
 -- Legacy optics retain their required mount after migration.
 if (c.Scope or "")~="" and c.Rail~="JAZZ_"..family_name.."_Rail" then FirearmBase.SetWeaponComponent(self,"Rail","JAZZ_"..family_name.."_Rail",true) end
 present(self)
end
local function setcomponent(self,slot,id,is_init)
 local definition=WeaponComponents[id];slot=slot or (definition and definition.Slot)
 if not is_init and not allowed(self,slot,id) then return false end
 FirearmBase.SetWeaponComponent(self,slot,id,is_init);present(self)
 if not is_init and not rawget(self,"is_clone") and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
 return self.components[slot]==id
end
local function visuals(self,vis)
 present(self);vis=vis or self.visual_obj;if not IsValid(vis) or vis.weapon~=self then return end
 if vis:GetEntity()~=self.Entity then vis:ChangeEntity(self.Entity) end
 FirearmBase.UpdateVisualObj(self,vis)
 local parts=vis.parts or empty_table;local c=self.components;local f=kind(self)
 local function entity(slot,name)
  if IsValid(parts[slot]) then parts[slot]:ChangeEntity(name);parts[slot]:SetAttachOffset(point(0,0,0)) end
 end
 if family_name=="SIG" then
  entity("Stock","JAZZ_SIG_"..f.."_Stock");entity("Magazine","JAZZ_SIG_"..f.."_Magazine");entity("Rail","JAZZ_SIG_Rail")
  if f=="Standard" or f=="Sniper" then entity("Bipod","JAZZ_SIG_"..f.."_Bipod") end
 else
  for _,slot in ipairs({"Stock","Magazine","Handguard","Rail","Under","Bipod"}) do if IsValid(parts[slot]) then parts[slot]:SetAttachOffset(point(0,0,0)) end end
  if IsValid(parts.Handguard) then parts.Handguard:SetVisible(f~="Mini" and c.Under~="JAZZ_Beryl_UnderGL") end
  if IsValid(parts.Rail) then parts.Rail:SetVisible(f~="Mini") end
  if c.Under=="JAZZ_Beryl_UnderGrip" then entity("Under",f=="Mini" and "JAZZ_Beryl_GripMini" or "JAZZ_Beryl_GripRIS") end
 end
 if IsValid(parts.Scope) then
  local crest=family_name=="SIG" and 131.9 or f=="Mini" and 129.782 or 136.91
  local shift=f=="Mini" and c.Scope=="JAZZ_CombatScope_2x" and 44 or 0
  if c.Scope=="JAZZ_Scope_12x" then
   -- Keep both ends of the visual on the short rail.
   parts.Scope:SetScale(f=="Mini" and 84 or 100)
   if f=="Mini" then shift=30;crest=crest-1 end
  end
  parts.Scope:SetAttachOffset(point(shift,0,crest-150+(optic_z[c.Scope] or 2)))
 end
end
for _,cls in ipairs(hosts) do cls.Setcomponents=setcomponents;cls.SetWeaponComponent=setcomponent;cls.UpdateVisualObj=visuals end
