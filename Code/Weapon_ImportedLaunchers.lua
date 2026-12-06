-- Keep internal rounds inside their tubes. Pzf 3 has a separate visible loaded round.
local function internal_rocket(self)
 local vis=self.visual_obj
 if IsValid(vis) then vis:DestroyAttaches("OrdnanceVisual") end
end
function OnMsg.ClassesBuilt()
 for _,id in ipairs({"CarlGustafM2","M1A1Bazooka","M72LAW","M202FLASH","RPG22"}) do
  g_Classes[id].UpdateRocket=internal_rocket
 end
 function Panzerfaust3:UpdateRocket()
  local vis=self.visual_obj
  if not IsValid(vis) then return end
  vis:DestroyAttaches("OrdnanceVisual")
  if self.ammo and self.ammo.Amount>0 then
   local rocket=PlaceObject("OrdnanceVisual",{fx_actor_class=self.ammo.class})
   rocket:DestroyAttaches()
   rocket:ChangeEntity("JAZZ_Panzerfaust3_Round")
   vis:Attach(rocket,vis:GetSpotBeginIndex("Origin"))
  end
 end
end

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_CarlGustafM2",Inherit="Warhead_Frag",group="JAZZ launchers",id="JAZZ_FX_CarlGustafM2"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_GM94",Inherit="_40mmFragGrenade",group="JAZZ launchers",id="JAZZ_FX_GM94"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_M1A1Bazooka",Inherit="Warhead_Frag",group="JAZZ launchers",id="JAZZ_FX_M1A1Bazooka"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_M72LAW",Inherit="Warhead_Frag",group="JAZZ launchers",id="JAZZ_FX_M72LAW"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_M202FLASH",Inherit="Warhead_Frag",group="JAZZ launchers",id="JAZZ_FX_M202FLASH"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_Panzerfaust3",Inherit="Warhead_Frag",group="JAZZ launchers",id="JAZZ_FX_Panzerfaust3"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_RPG22",Inherit="Warhead_Frag",group="JAZZ launchers",id="JAZZ_FX_RPG22"})
