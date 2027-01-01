-- JAZZ-WEAPON-MP5-001: one catalogue MP5, legacy IDs retain save compatibility.
local barrels={JAZZ_MP5_BarrelNormal='Standard',JAZZ_MP5_BarrelShort='Short',JAZZ_MP5_BarrelSD='SD'}
local stocks={JAZZ_MP5_StockFixed='Fixed',JAZZ_MP5_StockSliding='Sliding',JAZZ_MP5_StockRetracted='Retracted',JAZZ_MP5_StockCap='Cap'}
local function family(w) return barrels[(w.components or empty_table).Barrel] or 'Standard' end
local function present(w)
 local c=w.components or empty_table;local f=family(w)
 if f=='Standard' and c.Handguard=='JAZZ_MP5_HandguardRIS' then f='RIS' end
 w.Entity='JAZZ_MP5_'..f
 local model=f=='SD' and MP5SD or f=='Short' and MP5K or c.Conversion=='JAZZ_MP5_TriggerA2' and MP5A2 or MP5A4
 w.DisplayName=model.DisplayName
 w.DisplayNamePlural=model.DisplayNamePlural or model.DisplayName
 local mag=c.Magazine=='JAZZ_MagDrum_30_50' and '50' or c.Magazine=='JAZZ_MagSmall30_15_MP5' and '15' or '30'
 w.Icon='Mod/e6L4ECj/WeaponIcons/MP5_'..f..'_'..(stocks[c.Stock] or 'Fixed')..'_'..mag..'.png'
 w.AvailableAttacks=c.Conversion=='JAZZ_MP5_TriggerA2' and {'AutoFire','SingleShot','RunAndGun','JAZZ_Zipper'} or {'BurstFire','AutoFire','SingleShot','RunAndGun','JAZZ_Zipper'}
 w.MaxAimActions=f=='Short' and 2 or MP5.MaxAimActions
end
function MP5:Setcomponents(c)
 self.components=c or {};c=self.components
 local legacy=not barrels[c.Barrel]
 if not barrels[c.Barrel] then FirearmBase.SetWeaponComponent(self,'Barrel',self.class=='MP5K' and 'JAZZ_MP5_BarrelShort' or self.class=='MP5SD' and 'JAZZ_MP5_BarrelSD' or 'JAZZ_MP5_BarrelNormal',true) end
 if not stocks[c.Stock] then
  local st=(c.Stock=='JAZZ_StockLightFolded' or c.Stock=='JAZZ_StockFolded') and 'Retracted' or (c.Stock=='JAZZ_StockLightUnFolded' or c.Stock=='JAZZ_StockLight') and 'Sliding' or self.class=='MP5K' and 'Cap' or 'Fixed'
  FirearmBase.SetWeaponComponent(self,'Stock','JAZZ_MP5_Stock'..st,true)
 end
 if c.Conversion~='JAZZ_MP5_TriggerA2' and c.Conversion~='JAZZ_MP5_TriggerA4' then FirearmBase.SetWeaponComponent(self,'Conversion',self.class=='MP5A2' and 'JAZZ_MP5_TriggerA2' or 'JAZZ_MP5_TriggerA4',true) end
 -- Old K carried a separate grip; the source K foreend already includes it.
 if legacy and family(self)=='Short' and c.Under=='JAZZ_VerticalGrip' then FirearmBase.SetWeaponComponent(self,'Under','',true) end
 if not c.Handguard or c.Handguard=='' then FirearmBase.SetWeaponComponent(self,'Handguard',family(self)=='Standard' and ((c.Side or '')~='' or (c.Under or '')~='') and 'JAZZ_MP5_HandguardRIS' or 'JAZZ_MP5_HandguardStandard',true) end
 if family(self)=='SD' then FirearmBase.SetWeaponComponent(self,'Muzzle','JAZZ_SuppressorIntegrated',true)
 elseif not c.Muzzle or c.Muzzle=='' or c.Muzzle=='JAZZ_DefMuzzle' then FirearmBase.SetWeaponComponent(self,'Muzzle','JAZZ_MP5_Muzzle',true) end
 if JAZZ_RailHealWeapon then JAZZ_RailHealWeapon(self) end
 present(self)
end
function MP5:SetWeaponComponent(slot,id,is_init)
 local def=WeaponComponents[id];slot=slot or (def and def.Slot);local c=self.components or empty_table
 if slot=='Barrel' then
  if not barrels[id] then return false end
  if id~='JAZZ_MP5_BarrelNormal' and c.Handguard=='JAZZ_MP5_HandguardRIS' then return false end
 elseif slot=='Handguard' then
  if id~='JAZZ_MP5_HandguardStandard' and id~='JAZZ_MP5_HandguardRIS' then return false end
  if id=='JAZZ_MP5_HandguardRIS' and family(self)~='Standard' then return false end
  if id=='JAZZ_MP5_HandguardStandard' and ((c.Side or '')~='' or (c.Under or '')~='') then return false end
 elseif slot=='Muzzle' and family(self)=='SD' and id~='JAZZ_SuppressorIntegrated' then return false
 elseif slot=='Muzzle' and family(self)~='SD' and id=='JAZZ_SuppressorIntegrated' then return false
 elseif (slot=='Side' or slot=='Under') and id and id~='' and c.Handguard~='JAZZ_MP5_HandguardRIS' then return false end
 FirearmBase.SetWeaponComponent(self,slot,id,is_init)
 if slot=='Barrel' and self.components.Barrel==id then
  if family(self)=='SD' then FirearmBase.SetWeaponComponent(self,'Muzzle','JAZZ_SuppressorIntegrated',true)
  elseif c.Muzzle=='JAZZ_SuppressorIntegrated' then FirearmBase.SetWeaponComponent(self,'Muzzle','JAZZ_MP5_Muzzle',true) end
 end
 present(self)
 if not is_init and not rawget(self,'is_clone') and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
 return self.components[slot]==id
end
function MP5:UpdateVisualObj(vis)
 present(self);vis=vis or self.visual_obj;if not IsValid(vis) or vis.weapon~=self then return end
 if vis:GetEntity()~=self.Entity then vis:ChangeEntity(self.Entity) end
 FirearmBase.UpdateVisualObj(self,vis)
 local parts=vis.parts or empty_table;local c=self.components
 -- The source parts share a common origin; never accumulate attachment offsets.
 for _,slot in ipairs({'Stock','Magazine','Rail'}) do if IsValid(parts[slot]) then parts[slot]:SetAttachOffset(point(0,0,0)) end end
 if IsValid(parts.Magazine) and c.Magazine=='JAZZ_MagSmall30_15_MP5' then parts.Magazine:SetAttachOffset(point(94,0,38)) end
 local z={JAZZ_Reflex_Aimpoint5000=7,JAZZ_Reflex_Closed=3,JAZZ_Reflex_Open=2,JAZZ_Reflex_M68=2,JAZZ_Reflex_Eotech=2,JAZZ_CombatScope_2x=5,JAZZ_CombatScope_FeroZ24=18,JAZZ_Scope_DA15_6x=5}
 if IsValid(parts.Scope) then parts.Scope:SetAttachOffset(point(0,0,z[c.Scope] or 0)) end
 -- The Glock-donor tactical grip has a lower clamp than the vertical grip.
 -- Measured RIS bottom 61.42 mm; donor top at this socket 56.86 mm.
 if IsValid(parts.Under) then parts.Under:SetAttachOffset(point(0,0,c.Under=='JAZZ_TacGrip' and 5 or 0)) end
end
for _,cls in ipairs({MP5A2,MP5A4,MP5K,MP5SD}) do
 cls.Setcomponents=MP5.Setcomponents;cls.SetWeaponComponent=MP5.SetWeaponComponent;cls.UpdateVisualObj=MP5.UpdateVisualObj
end
