-- JAZZ-WEAPON-SHOTGUNS-001. Original meshes share the trigger origin.
local tactical='JAZZ_R870_TacticalKit'
local function is_tactical(w) return (w.components or empty_table).Conversion==tactical end
local function present(w)
 local c=w.components or empty_table
 local tac=is_tactical(w)
 w.Entity=tac and 'JAZZ_R870Tactical' or 'JAZZ_R870_Body'
 local short=c.Barrel=='JAZZ_R870_BarrelShort'
 local pistol=c.Stock=='JAZZ_R870_PistolStock'
 w.Icon='Mod/e6L4ECj/WeaponIcons/'..(tac and 'R870Tactical' or 'R870_'..(short and 'Short' or 'Normal')..'_'..(pistol and 'Pistol' or 'Stock'))..'.png'
end
function OnMsg.ClassesBuilt()
rawset(R870, "Setcomponents", function(self, c)
 self.components=c or {}
 for slot,id in pairs({Barrel='JAZZ_R870_Barrel',Stock='JAZZ_R870_Stock',Handguard='JAZZ_R870_Handguard'}) do
  local current=self.components[slot]
  if not current or current=='' then FirearmBase.SetWeaponComponent(self,slot,id,true) end
 end
 if not is_tactical(self) and (self.components.Scope or '')~='' then FirearmBase.SetWeaponComponent(self,'Scope','',true) end
 present(self)
end)
rawset(R870, "SetWeaponComponent", function(self, slot, id, is_init)
 local def=WeaponComponents[id];slot=slot or (def and def.Slot)
 if slot=='Scope' and id and id~='' and not is_tactical(self) then return false end
 if is_tactical(self) and (slot=='Barrel' or slot=='Stock' or slot=='Handguard') then return false end
 if slot=='Conversion' and id~=tactical then FirearmBase.SetWeaponComponent(self,'Scope','',is_init) end
 FirearmBase.SetWeaponComponent(self,slot,id,is_init)
 present(self)
 if not is_init and not rawget(self,'is_clone') and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then JazzWeaponIcon_ScheduleWeaponDisplayRefresh() end
 return self.components[slot]==id
end)
rawset(R870, "UpdateVisualObj", function(self, vis)
 present(self);vis=vis or self.visual_obj
 if not IsValid(vis) or vis.weapon~=self then return end
 if vis:GetEntity()~=self.Entity then vis:ChangeEntity(self.Entity) end
 local tac=is_tactical(self)
 local pistol=self.components.Stock=='JAZZ_R870_PistolStock'
 if tac then
  local compact=self.components.Barrel=='JAZZ_R870_BarrelShort'
  local state=compact and (pistol and 'jazz_compact_pistol' or 'jazz_compact') or (pistol and 'jazz_pistol' or 'idle')
  if vis:HasState(state) and vis:GetStateText()~=state then vis:SetState(state) end
 end
 FirearmBase.UpdateVisualObj(self,vis)
 for _,slot in ipairs({'Barrel','Stock','Handguard'}) do
  local part=(vis.parts or empty_table)[slot]
  if IsValid(part) then
   if tac and pistol and slot=='Stock' and vis:HasState('jazz_pistol') then
    vis:Attach(part,vis:GetSpotBeginIndex('Origin'));part:SetAttachOffset(point(-24,0,24))
   elseif tac then DoneObject(part);vis.parts[slot]=nil
   else vis:Attach(part,vis:GetSpotBeginIndex('Origin'));part:SetAttachOffset(point(0,0,0)) end
  end
 end
end)
rawset(Saiga12, "UpdateVisualObj", function(self, vis)
 vis=vis or self.visual_obj;if not IsValid(vis) or vis.weapon~=self then return end
 FirearmBase.UpdateVisualObj(self,vis)
 local mag=(vis.parts or empty_table).Magazine
 if IsValid(mag) then vis:Attach(mag,vis:GetSpotBeginIndex('Origin'));mag:SetAttachOffset(point(0,0,0)) end
end)

end -- ClassesBuilt: all generated weapon classes now exist.
