-- JAZZ-WEAPON-G36-001: one platform; G36c retained for old saves/loadouts.
-- Reuse the existing paid-rail contract for the legacy save ID.
JAZZ_RailRules.G36c=JAZZ_RailRules.G36
local function family(w)
 local id=(w.components or empty_table).Barrel
 return id=='JAZZ_G36_BarrelMG' and 'MG' or id=='JAZZ_G36_BarrelShort' and 'Short' or 'Standard'
end
local function presentation(w)
 local f=family(w);local c=w.components or empty_table
 local class=f=='MG' and 'LightMachineGun' or f=='Short' and 'Carbine' or 'AssaultRifle'
 local base=f=='MG' and LightMachineGun or f=='Short' and Carbine or AssaultRifle
 w.object_class,w.WeaponType,w.ImpactForce=class,base.WeaponType,base.ImpactForce
 local ancestors={};for k,v in pairs((w.class=='G36c' and G36c or G36).__ancestors) do ancestors[k]=v end
 ancestors.AssaultRifle,ancestors.Carbine,ancestors.LightMachineGun=nil,nil,nil;ancestors[class]=true;w.__ancestors=ancestors
 w.AvailableAttacks=f=='MG' and {'MGBurstFire','BurstFire','SingleShot','JAZZ_ControllableBurst','JAZZ_LargeAutoFire','JAZZ_TargetSweep'}
  or f=='Short' and {'BurstFire','AutoFire','SingleShot','RunAndGun_Carbine','JAZZ_TargetSweep'}
  or {'BurstFire','AutoFire','SingleShot','JAZZ_ManeuverAR','JAZZ_ControllableBurst','JAZZ_LargeAutoFire'}
 w.WeaponSizeClass=f=='Short' and 'Carbine' or 'Long'
 w.Entity='JAZZ_G36_'..f
 local folded=c.Stock=='JAZZ_G36_StockFolded' or c.Stock=='JAZZ_StockFolded' or c.Stock=='JAZZ_StockLightFolded'
 w.Icon='Mod/e6L4ECj/WeaponIcons/G36_'..f..(folded and '_Folded' or '')..(c.Magazine=='JAZZ_MagDrum_30_100_cumbersome' and '_Drum' or '')..'.png'
 local kit=WeaponComponents[c.Barrel or 'JAZZ_G36_BarrelNormal'];w.DisplayName=kit and kit.DisplayName or G36.DisplayName;w.DisplayNamePlural=w.DisplayName
end
function G36:Setcomponents(c)
 self.components=c or {};local old=self.components.Barrel
 if old~='JAZZ_G36_BarrelNormal' and old~='JAZZ_G36_BarrelShort' and old~='JAZZ_G36_BarrelMG' then
  FirearmBase.SetWeaponComponent(self,'Barrel',self.class=='G36c' and 'JAZZ_G36_BarrelShort' or 'JAZZ_G36_BarrelNormal',true)
 end
 if self.components.Muzzle=='JAZZ_DefMuzzle' then FirearmBase.SetWeaponComponent(self,'Muzzle','JAZZ_G36_Muzzle',true) end
 local stock=self.components.Stock
 if stock=='JAZZ_StockLightUnFolded' or stock=='JAZZ_StockNormal' then FirearmBase.SetWeaponComponent(self,'Stock','JAZZ_G36_Stock',true)
 elseif stock=='JAZZ_StockLightFolded' or stock=='JAZZ_StockFolded' then FirearmBase.SetWeaponComponent(self,'Stock','JAZZ_G36_StockFolded',true) end
 if (self.components.Scope or '')=='' then FirearmBase.SetWeaponComponent(self,'Scope',family(self)=='Short' and 'JAZZ_G36_Ironsight' or 'JAZZ_G36Sight',true) end
 if JAZZ_RailHealWeapon then JAZZ_RailHealWeapon(self) end
 presentation(self)
end
function G36:SetWeaponComponent(slot,id,is_init)
 local def=WeaponComponents[id];slot=slot or (def and def.Slot)
 if slot=='Barrel' and id~='JAZZ_G36_BarrelNormal' and id~='JAZZ_G36_BarrelShort' and id~='JAZZ_G36_BarrelMG' then return false end
 -- The MG kit's integral bipod occupies the lower mounting area. Keep existing
 -- removable equipment rather than silently consuming it on a kit change.
 if slot=='Barrel' and id=='JAZZ_G36_BarrelMG' and (self.components.Under or '')~='' and not is_init then return false end
 if slot=='Under' and family(self)=='MG' and id and id~='' then return false end
 FirearmBase.SetWeaponComponent(self,slot,id,is_init)
 if slot=='Barrel' and self.components.Barrel==id then
  local scope=self.components.Scope
  if scope=='JAZZ_G36Sight' or scope=='JAZZ_G36_Ironsight' then FirearmBase.SetWeaponComponent(self,'Scope',family(self)=='Short' and 'JAZZ_G36_Ironsight' or 'JAZZ_G36Sight',true) end
 end
 presentation(self)
 if not is_init and not rawget(self,'is_clone') and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
end
function G36:UpdateVisualObj(vis)
 presentation(self);vis=vis or self.visual_obj;if not IsValid(vis) or vis.weapon~=self then return end
 if vis:GetEntity()~=self.Entity then vis:ChangeEntity(self.Entity) end
 FirearmBase.UpdateVisualObj(self,vis)
 local f=family(self);local c=self.components;local p=vis.parts or empty_table
 local function entity(slot,name,offset)
  if IsValid(p[slot]) then p[slot]:ChangeEntity(name);p[slot]:SetAttachOffset(offset or point(0,0,0)) end
 end
 entity('Magazine',c.Magazine=='JAZZ_MagDrum_30_100_cumbersome' and 'JAZZ_G36_Drum' or 'JAZZ_G36_Magazine')
 local folded=c.Stock=='JAZZ_G36_StockFolded' or c.Stock=='JAZZ_StockFolded' or c.Stock=='JAZZ_StockLightFolded'
 if c.Stock=='JAZZ_StockHeavy' then entity('Stock','WeaponAttA_StockHKG36_03',point(-139,-4,110))
 else entity('Stock',folded and 'JAZZ_G36_StockFolded' or 'JAZZ_G36_Stock') end
 if c.Muzzle=='JAZZ_G36_Muzzle' or c.Muzzle=='JAZZ_DefMuzzle' then entity('Muzzle','JAZZ_G36_'..f..'_Muzzle')
 elseif IsValid(p.Muzzle) then
  -- The authored flash hider is removed here. Seat replacement equipment on
  -- the bare barrel socket, not on the removed flash hider's forward tip.
  local tip=vis:GetSpotBeginIndex('Muzzletip')
  if tip~=-1 then vis:Attach(p.Muzzle,tip);p.Muzzle:SetAttachOffset(point(0,0,0)) end
 end
 entity('Mount','JAZZ_G36_'..(f=='Short' and 'Short' or 'Standard')..'_SideRails')
 local own=c.Scope=='JAZZ_G36_Ironsight' or c.Scope=='JAZZ_G36Sight' or c.Scope=='JAZZ_G36Scope'
 if own then
  entity('Scope',c.Scope=='JAZZ_G36_Ironsight' and 'JAZZ_G36_Rail' or 'JAZZ_G36_Optic',point(-70,0,-195))
 elseif IsValid(p.Scope) then
  local long=c.Scope=='JAZZ_Scope_12x' or c.Scope=='JAZZ_NightScope' or c.Scope=='JAZZ_Scope_6x' or c.Scope=='JAZZ_Scope_Scout'
  p.Scope:SetAttachOffset(point(long and -68 or -29,0,-18))
 end
 if IsValid(p.Rail) then
  if own then DoneObject(p.Rail);p.Rail=nil
  else entity('Rail','JAZZ_G36_Rail') end
 end
 if IsValid(p.Under) then
  local launcher=c.Under=='JAZZ_GrenadeLauncher'
  local height=(c.Under=='JAZZ_TacGrip' or launcher) and 12 or 8
  p.Under:SetAttachOffset(point(launcher and f=='Short' and 80 or 0,0,height))
 end
 if IsValid(p.Side) then
  -- Face the visible side housing away from the rail.
  p.Side:SetAttachAxis(point(4096,0,0))
  p.Side:SetAttachAngle(-5400)
 end
end
G36c.Setcomponents=G36.Setcomponents
G36c.SetWeaponComponent=G36.SetWeaponComponent
G36c.UpdateVisualObj=G36.UpdateVisualObj
