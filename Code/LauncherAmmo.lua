-- JAZZ-LAUNCHER-AMMO-001: native illumination object, only after a resolved shot.
function OnMsg.Attack(action, results, args, combat_starting, attacker)
 local ammo=results and results.ordnance
 if not ammo or ammo.class~='JAZZ_AMMO_M583A1' or results.jazz_flare_created or not results.fired or results.fired<=0 or (args and args.prediction) then return end
 local pos=results.explosion_pos or results.target_pos or (args and args.explosion_pos)
 if not pos then return end
 results.jazz_flare_created=true
 local flare=PlaceInventoryItem('FlareStick')
 flare.ThrowNoise=0
 flare:OnLand(attacker or (args and args.obj),{explosion_pos=pos},nil)
 DoneObject(flare)
end

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_VOG25",Inherit="_40mmFragGrenade",group="JAZZ launcher ammo",id="JAZZ_AmmoFX_JAZZ_AMMO_VOG25"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_VOG25P",Inherit="_40mmFragGrenade",group="JAZZ launcher ammo",id="JAZZ_AmmoFX_JAZZ_AMMO_VOG25P"})

PlaceObj("ActionFXObject",{Action="Spawn",Actor="JAZZ_AMMO_7G21",Attach=true,Moment="start",Object="Weapon_MilkorMGL_Shell",group="JAZZ launcher ammo",id="JAZZ_AmmoSpawn_JAZZ_AMMO_7G21"})

PlaceObj("ActionFXObject",{Action="Spawn",Actor="JAZZ_AMMO_VDG40",Attach=true,Moment="start",Object="Weapon_MilkorMGL_Shell",group="JAZZ launcher ammo",id="JAZZ_AmmoSpawn_JAZZ_AMMO_VDG40"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_M433",Inherit="_40mmFragGrenade",group="JAZZ launcher ammo",id="JAZZ_AmmoFX_JAZZ_AMMO_M433"})

PlaceObj("ActionFXObject",{Action="Spawn",Actor="JAZZ_AMMO_M576",Attach=true,Moment="start",Object="Weapon_MilkorMGL_Shell",group="JAZZ launcher ammo",id="JAZZ_AmmoSpawn_JAZZ_AMMO_M576"})

PlaceObj("ActionFXObject",{Action="Spawn",Actor="JAZZ_AMMO_M583A1",Attach=true,Moment="start",Object="Weapon_MilkorMGL_Shell",group="JAZZ launcher ammo",id="JAZZ_AmmoSpawn_JAZZ_AMMO_M583A1"})

PlaceObj("ActionFXObject",{Action="Spawn",Actor="JAZZ_AMMO_VGM93400",Attach=true,Moment="start",Object="Weapon_MilkorMGL_Shell",group="JAZZ launcher ammo",id="JAZZ_AmmoSpawn_JAZZ_AMMO_VGM93400"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_PG7VL",Inherit="Warhead_Frag",group="JAZZ launcher ammo",id="JAZZ_AmmoFX_JAZZ_AMMO_PG7VL"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_OG7",Inherit="Warhead_Frag",group="JAZZ launcher ammo",id="JAZZ_AmmoFX_JAZZ_AMMO_OG7"})

PlaceObj("ActionFXInherit_Actor",{Actor="JAZZ_AMMO_TBG7",Inherit="Warhead_Frag",group="JAZZ launcher ammo",id="JAZZ_AmmoFX_JAZZ_AMMO_TBG7"})
