-- JAZZ-WEAPON-G3-001. Existing IDs remain loadable; the kit selects the role.
local kits={JAZZ_G3_BarrelNormal='Standard',JAZZ_G3_BarrelShort='Short',JAZZ_G3_BarrelSniper='Sniper'}
-- Rail crest is z=155.026 mm; Scope socket is z=154 mm.
-- Clamp jaws overlap the rail by 3 mm instead of resting on its crest.
-- Fero has a receiver claw mount and seats separately, without the rail.
local optic_z={JAZZ_Reflex_Aimpoint5000=16,JAZZ_Reflex_Closed=3,JAZZ_Reflex_Eotech=2,JAZZ_Reflex_M68=2,JAZZ_CombatScope_2x=5,JAZZ_NightScope=6,JAZZ_Scope_6x=2,JAZZ_Scope_12x=5,JAZZ_Scope_Scout=2,JAZZ_CombatScope_FeroZ24=18,JAZZ_Scope_DA15_6x=5}
local function family(w) return kits[(w.components or empty_table).Barrel] or 'Standard' end
local function stock(w)
 local id=(w.components or empty_table).Stock
 return id=='JAZZ_G3_StockRetracted' and 'Retracted' or id=='JAZZ_G3_StockTelescopic' and 'Telescopic' or 'Fixed'
end
local function presentation(w)
 local f=family(w);local c=w.components or empty_table
 local class=f=='Sniper' and 'SniperRifle' or f=='Short' and 'Carbine' or 'BattleRifle'
 local base=f=='Sniper' and SniperRifle or f=='Short' and Carbine or BattleRifle
 w.object_class,w.WeaponType,w.ImpactForce=class,base.WeaponType,base.ImpactForce
 local ancestors={};for k,v in pairs(G3A3.__ancestors) do ancestors[k]=v end
 ancestors.BattleRifle,ancestors.Carbine,ancestors.SniperRifle=nil,nil,nil;ancestors[class]=true;w.__ancestors=ancestors
 w.AvailableAttacks=f=='Sniper' and {'SingleShot','JAZZ_JokerShot','JAZZ_Bullseye'}
  or f=='Short' and {'BurstFire','AutoFire','SingleShot','RunAndGun_Carbine','JAZZ_TargetSweep'}
  or {'BurstFire','AutoFire','SingleShot','JAZZ_Salvo','JAZZ_LargeAutoFire'}
 w.WeaponSizeClass=f=='Short' and 'Carbine' or 'Long'
 w.Entity='JAZZ_G3_'..f
 local capacity=c.Magazine=='JAZZ_MagDrum_30_50' and '_Drum' or c.Magazine=='JAZZ_MagSmall20_10_G3' and '_Small' or ''
 w.Icon='Mod/e6L4ECj/WeaponIcons/G3_'..f..'_'..stock(w)..capacity..'.png'
 local kit=WeaponComponents[c.Barrel or 'JAZZ_G3_BarrelNormal']
 w.DisplayName=kit and kit.DisplayName or G3A3.DisplayName;w.DisplayNamePlural=w.DisplayName
 if f=='Standard' and stock(w)~='Fixed' then w.DisplayName=G3A4.DisplayName;w.DisplayNamePlural=w.DisplayName end
end
local function fit_stock(w)
 local f=family(w)
 if f=='Sniper' and stock(w)~='Fixed' then FirearmBase.SetWeaponComponent(w,'Stock','JAZZ_G3_StockFixed',true)
 elseif f=='Short' and stock(w)=='Fixed' then FirearmBase.SetWeaponComponent(w,'Stock','JAZZ_G3_StockTelescopic',true) end
end
function G3A3:Setcomponents(c)
 self.components=c or {}
 if not kits[self.components.Barrel] then FirearmBase.SetWeaponComponent(self,'Barrel',self.class=='G3SniperV1' and 'JAZZ_G3_BarrelSniper' or 'JAZZ_G3_BarrelNormal',true) end
 local st=self.components.Stock
 if not st or st=='' or st=='JAZZ_StockNormal' or st=='JAZZ_StockHeavy' then
  FirearmBase.SetWeaponComponent(self,'Stock',self.class=='G3A4' and 'JAZZ_G3_StockTelescopic' or 'JAZZ_G3_StockFixed',true)
 elseif st=='JAZZ_StockLightFolded' or st=='JAZZ_StockFolded' then FirearmBase.SetWeaponComponent(self,'Stock','JAZZ_G3_StockRetracted',true)
 elseif st=='JAZZ_StockLightUnFolded' or st=='JAZZ_StockLight' then FirearmBase.SetWeaponComponent(self,'Stock','JAZZ_G3_StockTelescopic',true) end
 if not self.components.Muzzle or self.components.Muzzle=='' or self.components.Muzzle=='JAZZ_DefMuzzle' then FirearmBase.SetWeaponComponent(self,'Muzzle','JAZZ_G3_Muzzle',true) end
 if JAZZ_RailHealWeapon then JAZZ_RailHealWeapon(self) end
 fit_stock(self);presentation(self)
end
function G3A3:SetWeaponComponent(slot,id,is_init)
 local def=WeaponComponents[id];slot=slot or (def and def.Slot)
 local f=family(self)
 if slot=='Barrel' then
  if not kits[id] then return false end
  if id=='JAZZ_G3_BarrelShort' and (self.components.Bipod or '')~='' then return false end
 elseif slot=='Bipod' and f=='Short' and id and id~='' then return false
 elseif slot=='Stock' then
  if id~='JAZZ_G3_StockFixed' and id~='JAZZ_G3_StockTelescopic' and id~='JAZZ_G3_StockRetracted' then return false end
  if f=='Sniper' and id~='JAZZ_G3_StockFixed' or f=='Short' and id=='JAZZ_G3_StockFixed' then return false end
 end
 FirearmBase.SetWeaponComponent(self,slot,id,is_init)
 if slot=='Barrel' and self.components.Barrel==id then fit_stock(self) end
 presentation(self)
 if not is_init and not rawget(self,'is_clone') and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
end
function G3A3:UpdateVisualObj(vis)
 presentation(self);vis=vis or self.visual_obj;if not IsValid(vis) or vis.weapon~=self then return end
 if vis:GetEntity()~=self.Entity then vis:ChangeEntity(self.Entity) end
 FirearmBase.UpdateVisualObj(self,vis)
 local f=family(self);local c=self.components;local parts=vis.parts or empty_table
 local function entity(slot,name,offset)
  if IsValid(parts[slot]) then parts[slot]:ChangeEntity(name);parts[slot]:SetAttachOffset(offset or point(0,0,0)) end
 end
 local shift=f=='Short' and -37 or f=='Sniper' and -4 or 0
 if c.Magazine=='JAZZ_MagSmall20_10_G3' then entity('Magazine','G3SniperMag_10',point(164+shift,0,62))
 else entity('Magazine',c.Magazine=='JAZZ_MagDrum_30_50' and 'JAZZ_G3_Drum' or 'JAZZ_G3_Magazine',point(shift,0,0)) end
 local st=stock(self);local se='JAZZ_G3_'..f..'_Stock'
 if f=='Standard' and st~='Fixed' then se='JAZZ_G3_Telescopic'..(st=='Retracted' and 'Retracted' or 'Stock') end
 if f=='Short' and st=='Retracted' then se='JAZZ_G3_Short_Retracted' end
 entity('Stock',se)
 if c.Muzzle=='JAZZ_G3_Muzzle' then entity('Muzzle','JAZZ_G3_'..f..'_Muzzle')
 elseif IsValid(parts.Muzzle) then
  local tip=f=='Short' and 410 or f=='Sniper' and 634 or 647
  parts.Muzzle:SetAttachOffset(point(tip+(c.Muzzle=='JAZZ_SuppressorImproved' and 18 or 0),0,f=='Sniper' and 105 or 107))
 end
 entity('Rail','JAZZ_G3_Rail',point(shift,0,0))
 -- Fero includes the receiver claw mount: do not draw a second rail through it.
 if IsValid(parts.Rail) then parts.Rail:SetVisible(c.Scope~='JAZZ_CombatScope_FeroZ24') end
 if IsValid(parts.Scope) then parts.Scope:SetAttachOffset(point(shift,0,optic_z[c.Scope] or 4)) end
 entity('Bipod','JAZZ_G3_Bipod',point(f=='Standard' and 11 or 0,0,0))
end
G3A4.Setcomponents=G3A3.Setcomponents
G3A4.SetWeaponComponent=G3A3.SetWeaponComponent
G3A4.UpdateVisualObj=G3A3.UpdateVisualObj
G3SniperV1.Setcomponents=G3A3.Setcomponents
G3SniperV1.SetWeaponComponent=G3A3.SetWeaponComponent
G3SniperV1.UpdateVisualObj=G3A3.UpdateVisualObj
