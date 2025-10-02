--No, it's a bad thing TFA, stop trying to steal my code biatch.


ZEXTest = false

local function ArmorGib(mdl,scale,dissapear,originalent,zombie,pbreak)
if CLIENT then return end
if !mdl or !originalent or !zombie then return end
local prop = ents.Create("prop_physics")
prop:SetModel(mdl)
if scale then
prop:SetModelScale(scale)
else
prop:SetModelScale(1)
end
prop:SetPos(originalent:GetPos())
prop:SetAngles(originalent:GetAngles())
prop:Spawn()
prop:SetColor(originalent:GetColor())
prop:SetMaterial(originalent:GetMaterial())
prop:SetSkin(originalent:GetSkin())
prop.Cannotbepicked = true
prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
if prop:GetPhysicsObject() and prop:GetPhysicsObject():IsValid() then
prop:GetPhysicsObject():AddAngleVelocity(Vector(100,0,0))
prop:GetPhysicsObject():SetVelocity(zombie:GetAngles():Forward()*-50 + zombie:GetAngles():Up()*150)
end
if dissapear then
timer.Simple(5,function()
if prop and prop:IsValid() then
prop:Remove()
end
end)
end
if pbreak then
if game.SinglePlayer() then
prop:GibBreakServer(Vector(0,0,0))
else
prop:GibBreakClient(Vector(0,0,0))
end
prop:Remove()
end
end

local function BombGib(mdl,scale,originalent,zombie,dmg,dist)
if CLIENT then return end
if !mdl or !originalent or !zombie then return end
local prop = ents.Create("prop_physics")
prop:SetModel(mdl)
if scale then
prop:SetModelScale(scale)
else
prop:SetModelScale(1)
end
prop:SetPos(originalent:GetPos())
prop:SetAngles(originalent:GetAngles())
prop:Spawn()
prop:SetColor(originalent:GetColor())
prop:SetMaterial(originalent:GetMaterial())
prop.Cannotbepicked = true
prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
if prop:GetPhysicsObject() and prop:GetPhysicsObject():IsValid() then
prop:GetPhysicsObject():AddAngleVelocity(Vector(100,0,0))
prop:GetPhysicsObject():SetVelocity(zombie:GetAngles():Forward()*-50 + zombie:GetAngles():Up()*150)
end
prop:AddCallback("PhysicsCollide",function(ent,data)
local d = DamageInfo()
d:SetDamage( dmg )
if ent.Owner and ent.Owner:IsValid() then
d:SetAttacker( ent.Owner )
d:SetInflictor( ent.Owner )
else
d:SetAttacker( ent )
d:SetInflictor( ent )
end
d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
util.BlastDamageInfo(d,ent:GetPos(),dist)
local efdata = EffectData()
efdata:SetOrigin(ent:GetPos())
util.Effect( "Explosion", efdata )
ent:Remove()
end)
end


function ZEXDoStun(ent,time,ff)
if CLIENT then return end
if ff and istable(ff) then
for k,v in pairs(ff) do
if ent:GetClass() == v then return end
end
end
if ent and ent:IsValid() then
if ent:IsPlayer() then
ent:Freeze(true)
end
if ent:IsNPC() then
ent:SetSchedule(SCHED_NPC_FREEZE)
end
timer.Simple(time,function()
if ent and ent:IsValid() then
if ent:IsPlayer() then
ent:Freeze(false)
end
if ent:IsNPC() then
ent:SetCondition(68)
end
end
end)
end
end

function ZEXAddInvinciblity(ent,time)
if !ent then return end
if ent:GetClass() != "npc_zombie" and ent:GetClass() != "npc_fastzombie" and ent:GetClass() != "npc_poisonzombie" and ent:GetClass() != "npc_zombie_torso" then return end
if ent:GetNWBool("IsRainbow") then return end
if CLIENT then return end
ent:SetNWBool("ZEXInvincible",true)
timer.Simple(time,function()
ent:SetNWBool("ZEXInvincible",false)
end)
end

local function CreateZombie(class,pos,ang,vel,col,ztype,parented,zparent,orig,specialities,zeffects)
if CLIENT then return end
if !class or !ztype then return end
local npc = ents.Create(class)
npc:SetMaterial(ztype)
if pos and pos != nil then
npc:SetPos(pos)
end
if ang and ang != nil then
npc:SetAngles(ang)
end
npc:Spawn()
if col and col != nil then
npc:SetColor(col)
end
if parented and zparent and zparent:IsValid() then
npc.zombparent = zparent
end
if vel and vel != nil then
npc:SetVelocity(vel)
end
if orig and orig:IsValid() then
if orig:GetNWBool("PVZHypnotized") then
npc:SetNWBool("PVZHypnotized",true)
end
if orig:GetNWBool("PVZPoisoned") then
npc:PVZPoison(1,15,5)
end
end
if specialities and specialities != nil then
for k,v in pairs(specialities) do
npc:SetNWBool(v,true)
end
end
if zeffects and zeffects != nil then
for k,v in pairs(zeffects) do
if v == "StunBrief" then
timer.Simple(0.3,function()
if npc and npc:IsValid() then
ZEXDoStun(npc,.8)
end
end)
end
end
end
end

local ZEXNoItems = {"IsStone","IsGrave","IsLil","IsLilPogo","IsPostman","IsReflect","IsCar","IsDigger","IsPlasmaShield","IsRocket","IsInvis","IsDisco","IsDino","IsMutated","IsElectric","IsHologram","IsFat"}
hook.Add("Tick","MD_ZombiesExpansion",function()
local noai = GetConVar("ai_disabled"):GetFloat()
for k,v in pairs(ents.GetAll()) do 
if v.zombparent and ((v.zombparent != nil and !v.zombparent:IsValid()) or (v.zombparent:IsNPC() and v.zombparent:GetNPCState() == NPC_STATE_DEAD)) then
v:TakeDamage(500)
v.zombparent = nil
end
end
for k,v in pairs(ents.FindByClass("npc_zombie")) do
if SERVER then
	if v.IsCopy then
	v:SetColor(Color(255,255,0))
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	if !v.InfoTable then
	v.InfoTable = {}
	end
	if v.ZEX then
	v.OriginalSize = 1
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	if v:GetMaterial() == "znrm" then
		v:SetNWBool("IsNormal",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsNormal")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zlil" then
		v:SetNWBool("IsLil",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsLil")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zexpbarrel" then
		v:SetNWBool("IsExplosiveB",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsExplosiveB")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcrate" then
		v:SetNWBool("IsCrate",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsCrate")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbucket" then
		v:SetNWBool("IsBucket",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBucket")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zpot" then
		v:SetNWBool("IsPot",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPot")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zpogo" then
		v:SetNWBool("IsPogo",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPogo")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zlilpogo" then
		v:SetNWBool("IsLilPogo",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsLilPogo")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "znewspaper" then
		v:SetNWBool("IsNewspaper",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsNewspaper")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zballoon" then
		v:SetNWBool("IsBalloon",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBalloon")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zmelonthrower" then
		v:SetNWBool("IsMelonThrower",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsMelonThrower")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcomputer" then
		v:SetNWBool("IsComputer",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsComputer")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zpostman" then
		v:SetNWBool("IsPostman",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPostman")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zreflect" then
		v:SetNWBool("IsReflect",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsReflect")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbarrier" then
		v:SetNWBool("IsBarrier",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBarrier")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcar" then
		v:SetNWBool("IsCar",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsCar")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zdig" then
		v:SetNWBool("IsDigger",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsDigger")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zplshield" then
		v:SetNWBool("IsPlasmaShield",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPlasmaShield")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zrocket" then
		v:SetNWBool("IsRocket",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsRocket")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zhooker" then
		v:SetNWBool("IsHooker",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsHooker")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zinvis" then
		v:SetNWBool("IsInvis",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsInvis")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zdisco" then
		v:SetNWBool("IsDisco",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsDisco")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbird" then
		v:SetNWBool("IsBird",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBird")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbox" then
		v:SetNWBool("IsBox",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBox")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zflamenco" then
		v:SetNWBool("IsFlamenco",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsFlamenco")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zelectric" then
		v:SetNWBool("IsElectric",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsElectric")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zdino" then
		v:SetNWBool("IsDino",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsDino")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zmutated" then
		v:SetNWBool("IsMutated",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsMutated")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zfoodfight" then
		v:SetNWBool("IsFoodFight",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsFoodFight")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zholo" then
		v:SetNWBool("IsHologram",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsHologram")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zfat" then
		v:SetNWBool("IsFat",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsFat")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zwb" then
		v:SetNWBool("IsWB",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsWB")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zskull" then
		v:SetNWBool("IsSkull",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsSkull")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zgrave" then
		v:SetNWBool("IsGrave",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsGrave")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zstone" then
		v:SetNWBool("IsStone",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsStone")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "ztwirl" then
		v:SetNWBool("IsTwirl",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsTwirl")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zacid" then
		v:SetNWBool("IsAcid",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsAcid")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcomputer2" then
		v:SetNWBool("IsComputer2",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsComputer2")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcomputer3" then
		v:SetNWBool("IsComputer3",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsComputer3")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbucket2" then
		v:SetNWBool("IsBucket2",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBucket2")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbucket3" then
		v:SetNWBool("IsBucket3",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBucket3")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcrate2" then
		v:SetNWBool("IsCrate2",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsCrate2")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zlilhorse" then
		v:SetNWBool("IsLilHorse",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsLilHorse")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zdancer" then
		v:SetNWBool("IsDancer",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsDancer")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zheal" then
		v:SetNWBool("IsHeal",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsHeal")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zghost" then
		v:SetNWBool("IsGhost",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsGhost")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zrobber" then
		v:SetNWBool("IsRobber",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsRobber")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zgunstealer" then
		v:SetNWBool("IsGunStealer",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsGunStealer")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zheadcannon" then
		v:SetNWBool("IsHeadCannon",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsHeadCannon")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zemp" then
		v:SetNWBool("IsEMP",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsEMP")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbombhead" then
		v:SetNWBool("IsBombHead",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBombHead")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zpolice" then
		v:SetNWBool("IsPolice",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPolice")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zbrick" then
		v:SetNWBool("IsBrick",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsBrick")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zxray" then
		v:SetNWBool("IsXRay",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsXRay")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zpaper" then
		v:SetNWBool("IsPaper",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPaper")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zlilpot" then
		v:SetNWBool("IsLilPot",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsLilPot")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zlilcan" then
		v:SetNWBool("IsLilCan",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsLilCan")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zrepro" then
		v:SetNWBool("IsReproduction",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsReproduction")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zrainbow" then
		v:SetNWBool("IsRainbow",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsRainbow")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "test" then
		v:SetNWBool("IsTest",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsTest")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	end
	if v:GetNWBool("IsNormal") then
	v:SetBodygroup(1,0)
	v:SetSaveValue("m_fIsHeadless",true)
	v:SetSaveValue("m_bHeadShot",true)
	if !v.SpawnedNrm then
	v.zmiName = "Standard Zombie"
	v.zmiTopDesc = "Regular everyday zombie."
	v.zmiSpecial = nil
	v.zmiDesc = "It's trying to eat your brain with it's claws."
	v.SpawnedNrm = true
	end
	end

	if v:GetNWBool("IsLil") then
		if !v.Spawned then
			v:SetModelScale(.7)
			v:SetHealth(25)
			v.zmiName = "Lil' Zombie"
			v.zmiTopDesc = "Regular zombie, but fast and little."
			v.zmiSpecial = nil
			v.zmiDesc = "It is a baby in both terms: he's little and he wants milk even when it's 22 years old."
			v.zmiToughness = "Weak"
			v.zmiSpeed = "Rapid"
			v.Spawned = true
		end
		v.OriginalSize = .7
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetPlaybackRate(1)
		else
		v:SetPlaybackRate(5)
			if v:IsOnGround() then
				if v:GetSequenceActivity(v:GetSequence()) == ACT_WALK then
					v:SetVelocity(v:GetAngles():Forward() * 100)
				end
			end
		end
	v:SetBodygroup(1,0)
	v:SetSaveValue("m_fIsHeadless",true)
	v:SetSaveValue("m_bHeadShot",true)
	end
	if v:GetNWBool("IsExplosiveB") then
		if !v.SpawnedBrl then
			v.barrel = ents.Create("prop_physics")
			v.barrel:SetModel("models/props_c17/oildrum001_explosive.mdl")
			v.barrel:SetPos(v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20)
			v.barrel:SetAngles(v:GetAngles())
			v.barrel:SetParent(v)
			v.barrel:Spawn()
			v.barrel.Cannotbepicked = true
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Explosive barrel Zombie"
			v.zmiTopDesc = "Wears an explosive barrel on the back, making him really powerful."
			v.zmiSpecial = "Explodes when attacks or dies"
			v.zmiDesc = "What seems he's doing is trying to explode while actually he's asking for help to remove the barrel."
			v.SpawnedBrl = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetNPCState() == NPC_STATE_DEAD and v.barrel and v.barrel:IsValid() then
		local d = DamageInfo()
		d:SetDamage( 100 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
		v.barrel:TakeDamageInfo(d)
		end
		end

	if v:GetNWBool("IsCrate") then
		if !v.SpawnedCrt then
			v.crate = ents.Create("prop_physics")
			v.crate:SetModel("models/props_junk/wood_crate001a.mdl")
			v.crate:SetPos(v:GetPos() + v:GetAngles():Forward() * -19 + v:GetAngles():Up() * 20)
			v.crate:SetAngles(v:GetAngles())
			v.crate:SetParent(v)
			v.crate:Spawn()
			v.crate.Cannotbepicked = true
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Crate Zombie"
			v.zmiTopDesc = "His crate on the back when broken, will unleash 2 little zombies."
			v.zmiSpecial = "Unleashes two lil' zombies if attacks or dies"
			v.zmiDesc = "A bad ended joke, most of the time on death. Of the victim."
			v.SpawnedCrt = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if !v.crate:IsValid() and v:IsValid() and !v.CrateDestroyed then
		v.CrateDestroyed = true
		v:SetMaterial("znrm")
		v:SetNWBool("IsCrate",false)
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 50,v:GetAngles(),nil,nil,"zlil")
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -50,v:GetAngles(),nil,nil,"zlil")
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.crate and v.crate:IsValid() then
		v.crate:TakeDamage(1000000)
		v.crate:Remove()
		end
		end
		if v:GetNWBool("IsPot") then
		if !v.SpawnedPot then
			v.pot = ents.Create("prop_physics")
			v.pot:SetModel("models/props_junk/terracotta01.mdl")
			v.pot:SetParent(v)
			v.pot:Activate()
			v.pot.Cannotbepicked = true
			v.pot:Fire("setparentattachment","head")
			v.Armor = 100
			v.OrigArmor = 100
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Flower pot Zombie"
			v.zmiTopDesc = "His flower pot gives him some protection than a regular zombie."
			v.zmiSpecial = nil
			v.zmiDesc = "He thinks that his pot on his head is a beatiful cone-shaped hat."
			v.zmiToughness = "Tough"
			v.SpawnedPot = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.pot and v.pot:IsValid() then
			v.pot:SetLocalAngles(Angle(0,0,150))
			v.pot:SetLocalPos(Vector(0,3,5))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.pot and v.pot:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsPot",false)
		ArmorGib("models/props_junk/terracotta01.mdl",1,true,v.pot,v,true)
		v.pot:Remove()
		v.pot = nil
		end
		end

		if v:GetNWBool("IsBucket") then
		if !v.SpawnedBck then
			v.bucket = ents.Create("prop_physics")
			v.bucket:SetModel("models/props_junk/MetalBucket01a.mdl")
			v.bucket:SetParent(v)
			v.bucket:Activate()
			v.bucket.Cannotbepicked = true
			v.bucket:Fire( "SetParentAttachment", "head" )
			v.HadBucket = true
			v.Armor = 150
			v.OrigArmor = 150
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Bucket Zombie"
			v.zmiTopDesc = "His bucket gives him more protection than a regular zombie."
			v.zmiSpecial = nil
			v.zmiDesc = "You're wrong: he's not the best in math."
			v.zmiToughness = "Resistant"
			v.SpawnedBck = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.bucket and v.bucket:IsValid() then
			v.bucket:SetLocalAngles(Angle(0,0,150))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.bucket and v.bucket:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsBucket",false)
		ArmorGib("models/props_junk/MetalBucket01a.mdl",1,true,v.bucket,v,false)
		v.bucket:Remove()
		v.bucket = nil
		end
		end

		if v:GetNWBool("IsPogo") then
		if !v.SpawnedPog then
			v.pogo = ents.Create("prop_physics")
			v.pogo:SetModel("models/props_c17/canister01a.mdl")
			v.pogo:SetParent(v)
			v.pogo:SetModelScale(1.2)
			v.pogo:SetPos(v:GetPos() + v:GetAngles():Forward() * 10 + v:GetAngles():Up() * 30)
			v.pogo:SetAngles(v:GetAngles() + Angle(0,0,180))
			v.pogo:SetModelScale(.9)
			v.pogo.hp = 50
			v.pogo:Spawn()
			v.pogo.Cannotbepicked = true
			v.pogo:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Pogo Zombie"
			v.zmiTopDesc = "Uses his pogo to jump over his enemies."
			v.zmiSpecial = "Can jump on your head and deal damage"
			v.zmiDesc = "He's afraid of squashing the brains, not eating them."
			v.zmiSpeed = "Rapid Hopping"
			v.SpawnedPog = true
			v:SetColor(Color(255,255,255,0))
			v:SetRenderMode( RENDERMODE_TRANSALPHA )
			v.pogorag = ents.Create("prop_dynamic")
			v.pogorag:SetModel("models/Humans/corpse1.mdl")
			v.pogorag:SetParent(v)
			v.pogorag:AddEffects(EF_BONEMERGE)
			--v.pogorag:Spawn()
			v.pogorag:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		end
		v:SetColor(Color(255,255,255,0))
		v:SetSaveValue("m_bHeadShot",true)
		if !v:GetNWBool("HasntPogo") then
		if v:IsOnGround() and v.pogo:IsValid() then
		if noai == 1 then
		v:SetVelocity(Vector(0,0,20))
		else
		v:SetVelocity(v:GetAngles():Forward() * 80 + Vector(0,0,50))
		end
		v:EmitSound("physics/rubber/rubber_tire_impact_hard1.wav")
		end
		if v:GetGroundEntity():IsValid() and !v:GetGroundEntity():IsWorld() and v.pogo:IsValid() then
		local d = DamageInfo()
		d:SetDamage( 3 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_CRUSH + DMG_ALWAYSGIB )
		v:GetGroundEntity():TakeDamageInfo(d)
		if v:GetGroundEntity():IsPlayer() or v:GetGroundEntity():IsNPC() then
		v:EmitSound("physics/body/body_medium_break"..math.random(2,4)..".wav")
		end
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.pogo:IsValid() then
		v.pogo:TakeDamage(100)	
		end
		end
		if v:GetNWBool("IsLilPogo") then
		if !v.Spawned then
			v.pogo = ents.Create("prop_physics")
			v.pogo:SetModel("models/props_c17/canister01a.mdl")
			v.pogo:SetParent(v)
			v.pogo:SetPos(v:GetPos() + v:GetAngles():Forward() * 10 + v:GetAngles():Up() * 10)
			v.pogo:SetAngles(v:GetAngles() + Angle(0,0,180))
			v.pogo:SetModelScale(.6)
			v.pogo.hp = 20
			v.pogo:Spawn()
			v.pogo.Cannotbepicked = true
			v.pogo:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v:SetModelScale(.7)
			v:SetHealth(25)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Lil' Pogo Zombie"
			v.zmiTopDesc = "Uses his toy pogo to jump over his enemies."
			v.zmiSpecial = "Can jump on your head and deal damage"
			v.zmiDesc = "It's still a baby: he has fun on a pogo stick."
			v.zmiToughness = "Weak"
			v.zmiSpeed = "Quick Hopping"
			v.Spawned = true
		end
		v.OriginalSize = .7
		v:SetSaveValue("m_bHeadShot",true)
		if v:IsOnGround() and v.pogo:IsValid() then
		if noai == 1 then
		v:SetVelocity(Vector(0,0,10))
		else
		v:SetVelocity(v:GetAngles():Forward() * 150 + Vector(0,0,40))
		end
		v:EmitSound("physics/rubber/rubber_tire_impact_hard1.wav")
		end
		if !v.pogo:IsValid() then
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetPlaybackRate(1)
		else
		v:SetPlaybackRate(5)
		if v:GetSequenceActivity(v:GetSequence()) == ACT_WALK then
			if v:IsOnGround() then
				v:SetVelocity(v:GetAngles():Forward() * 100)
			end
		end
		end
		end
		if v:GetGroundEntity():IsValid() and !v:GetGroundEntity():IsWorld() and v.pogo:IsValid() then
		local d = DamageInfo()
		d:SetDamage( 3 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_CRUSH + DMG_ALWAYSGIB )
		v:GetGroundEntity():TakeDamageInfo(d)
		if v:GetGroundEntity():IsPlayer() or v:GetGroundEntity():IsNPC() then
		v:EmitSound("physics/body/body_medium_break"..math.random(2,4)..".wav")
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.pogo:IsValid() then
		v.pogo:TakeDamage(100)	
		end
		end
		if v:GetNWBool("IsNewspaper") or v.HadNews then
		if !v.Spawned then
			v.HadNews = true
			v.Spawned = true
			v.zmiName = "Newspaper Zombie"
			v.zmiTopDesc = "His newspaper gives him protection, and when he loses it, he rages."
			v.zmiSpecial = "Becomes faster when loses his newspaper"
			v.zmiDesc = "He's reading the same news from 2009."
			v.zmiSpeed = "Normal then Hurried"
		end
		if !v.SpawnedNw then
			v:SetColor(Color(255,255,255))
			v.cantrigger = true
			v.startedtrigger = false
			v.stoppedtrigger = false
			v:SetNWBool("triggered",false)
			v.newspaper = ents.Create("prop_physics")
			v.newspaper:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
			v.newspaper:SetModel("models/props_junk/garbage_newspaper001a.mdl")
			v.newspaper:SetPos(v:GetPos() + v:GetAngles():Forward() * 25 + v:GetAngles():Up() * 39)
			v.newspaper:SetModelScale(1.2)
			v.newspaper.Cannotbepicked = true
			v.newspaper:SetParent(v)
			v.newspaper:SetOwner(v)
			v.newspaper.hp = 50
			v.newspaper:Spawn()
			v.newspaper:Activate()
			v.newspaper:Fire("setparentattachment","chest")
			--v.newspaper:SetParent(v)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.SpawnedNw = true
		end
		if v.newspaper and v.newspaper:IsValid() then
			v.newspaper:SetLocalPos(Vector(15,0,0))
			v.newspaper:SetLocalAngles(Angle(90,0,0))
		end
		v:SetSaveValue("m_bHeadShot",true)
		if !v.newspaper and !v.startedtrigger and v.cantrigger then
		v.startedtrigger = true
		v:EmitSound("Zombie.Die")
		timer.Simple(2,function()
		v:SetNWBool("triggered",true)
		v.cantrigger = false
		v.stoppedtrigger = true
		--v.startedtrigger = false
		end)
		end

		if v.startedtrigger and !v.stoppedtrigger then
		--v:SetNPCState(NPC_STATE_INVALID)
		v:SetColor(Color(255,0,255))
		end	
		if noai == 0 then
		if v:GetNWBool("triggered") then
		if v:GetEnemy() then
		if v:IsOnGround() then
		if v:GetNWBool("IsPogo") then
		v:SetVelocity(Vector(v:GetAngles():Forward().x * 180,v:GetAngles():Forward().y * 180,50))
		else
		v:SetVelocity(Vector(v:GetAngles():Forward().x * 180,v:GetAngles():Forward().y * 180,0))
		end
		v:SetKeyValue("playbackrate","3.5")
		end
		if v:GetEnemy():IsOnGround() then
		v:PointAtEntity(v:GetEnemy())
		v:SetAngles(Angle(0,v:GetAngles().y,0))
		end
		end
		end	
		end	
		if (v:GetNPCState() == NPC_STATE_DEAD or v == nil) and v.newspaper and v.newspaper:IsValid() then
		v.newspaper:TakeDamage(100)	
		v.cantrigger = false
		end
		end

	if v:GetNWBool("IsBalloon") then
		if !v.SpawnedBl then
			v.ripballoon = true
			timer.Simple(.1,function()
			v:SetPos(v:GetPos() + Vector(0,0,70))
			v.ripballoon = false
			end)
			v.balloon = ents.Create("prop_physics")
			v.balloon:SetModel("models/maxofs2d/balloon_classic.mdl")
			v.balloon:SetParent(v)
			v.balloon:SetPos(v:GetPos() + v:GetAngles():Forward() * -0 + v:GetAngles():Up() * 39)
			v.balloon:SetAngles(v:GetAngles() + Angle(-90,0,0))
			v.balloon.hp = 1
			v.balloon:SetModelScale(3)
			v.balloon:SetSkin(2)
			v.balloon:SetColor(Color(math.random(128,255),math.random(128,255),math.random(128,255)))
			v.balloon:Spawn()
			v.balloon.Cannotbepicked = true
			v.balloon:Activate()
			v.balloon:SetModelScale(3)
			--v.balloon:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Balloon Zombie"
			v.zmiTopDesc = "His balloon carries him above his enemies"
			v.zmiSpecial = "Can fly over you and can destroy his balloon manually"
			v.zmiDesc = "Before this happened, he had a job on a hotdog truck. With balloons obviously."
			v.zmiSpeed = "Flying"
			v.SpawnedBl = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if !v.balloon:IsValid() and !v.ripballoon then
		v.ripballoon = true
		end

		if !v.ripballoon then
		if v:GetEnemy() then
		v:PointAtEntity(v:GetEnemy())
		end
		v:SetAngles(Angle(90,v:GetAngles().y,v:GetAngles().z))
		local tracedata = {}
		tracedata.start = v:GetPos()
		tracedata.endpos = v:GetPos()+(v:GetAngles():Forward()*150)
		tracedata.filter = v
		local trace = util.TraceLine(tracedata)
		if trace.Hit then
		v.Velup = Vector(0,0,15)
		else 
		v.Velup = Vector(0,0,0)
		--v:SetVelocity(Vector(0,0,15))
		end	
		for c,en in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if en and en:IsValid() and v:Disposition(en) == D_HT and !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetSchedule(SCHED_MELEE_ATTACK1)
		end
		end
		v:SetVelocity(v.Velup + v:GetAngles():Up() * .2)
		if v:GetNPCState() == NPC_STATE_DEAD and v.balloon:IsValid() then
		v.balloon:TakeDamage(100)	
		end
		end
	end
	if v:GetNWBool("IsMelonThrower") then
		if !v.SpawnedMel then
			v.body = ents.Create("prop_dynamic")
			v.body:SetModel("models/player/zombie_soldier.mdl")
			v.body:SetParent(v)
			v.body:AddEffects(EF_BONEMERGE)
			v.body:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v.throwtimer = CurTime()
			v:SetHealth(500)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Soldier Zombie"
			v.zmiTopDesc = "Has more protection and throws explosive melons"
			v.zmiSpecial = "Throws explosive melons when he's distant"
			v.zmiDesc = "He confused his 'Super special weaponry', with melons."
			v.zmiToughness = "Powerful"
			v.SpawnedMel = true
		end
		if v.throwtimer and v.throwtimer <= CurTime() and v:GetEnemy() and v:GetEnemy():GetPos():Distance(v:GetPos()) >= 500 then
		if !v.Throwing then
			v.throwtimer = CurTime() + 3
			v.Throwing = true
			v:SetSchedule(SCHED_MELEE_ATTACK1)
			v:SetSequence("attacka")
			timer.Simple(1.1,function()
			if v and v:IsValid() then
			local melon = ents.Create("prop_physics")
			melon:SetModel("models/props_junk/watermelon01.mdl")
			melon:SetPos(v:GetPos() + v:GetAngles():Up() * 50 + v:GetAngles():Forward() * 20)
			melon:SetAngles(v:GetAngles())
			melon:SetOwner(v)
			melon:SetPhysicsAttacker(v)
			melon:Spawn()
			melon:Activate()
			--melon:SetVelocity(v:GetAngles():Up() * 1000 + ( melon:GetPos() - v:GetEnemy():GetPos() ):GetNormalized() * -100)
			melon:GetPhysicsObject():SetVelocity(v:GetAngles():Up() * 2700 + ( melon:GetPos() - v:GetEnemy():GetPos() ) * -50)
			melon:AddCallback("PhysicsCollide",function(ent,table)
			local d = DamageInfo()
			d:SetDamage( 100 )
			if v and v:IsValid() then
			d:SetAttacker( v )
			d:SetInflictor( v )
			end
			d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
			util.BlastDamageInfo(d,ent:GetPos(),100)
			local efdata = EffectData()
			efdata:SetOrigin(ent:GetPos())
			util.Effect( "Explosion", efdata )
			end)
			v.Throwing = false
			end
			end)
		end
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetNPCState() == NPC_STATE_DEAD and v.body and v.body:IsValid() then
		v.body:Remove()
		end
		end

	if v:GetNWBool("IsComputer") then
		if !v.SpawnedPC then
			v.computer = ents.Create("prop_physics")
			v.computer:SetModel("models/props_lab/monitor01a.mdl")
			v.computer:SetParent(v)
			v.computer:Activate()
			v.computer.Cannotbepicked = true
			v.computer:Fire("setparentattachment","head")
			v.Armor = 50 --let's be nice, don't make it start at 50 hp
			v.OrigArmor = 50 --let's be nice, don't make it start at 50 hp
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Computer Zombie"
			v.zmiTopDesc = "His monitor regenerates his health"
			v.zmiSpecial = "Regenerates health while wears the monitor"
			v.zmiDesc = "It's a gamer or a electrician? Even so, he doesn't know how to repair a computer."
			v.zmiToughness = "Tough then Regenerating"
			v.SpawnedPC = true
			timer.Create(v:EntIndex().."hpregen",1,0,function()
			if v.computer and v.computer:IsValid() then
			v.Armor = v.Armor + 10
			v.OrigArmor = v.OrigArmor + 10
			else
			timer.Remove(v:EntIndex().."hpregen")
			end
			end)
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.computer and v.computer:IsValid() then
			v.computer:SetLocalAngles(Angle(-30,0,0))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0  and v.computer and v.computer:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsComputer",false)
		ArmorGib("models/props_lab/monitor01a.mdl",1,true,v.computer,v,false)
		v.computer:Remove()
		v.computer = nil
		end
	end

	if v:GetNWBool("IsPostman") then
		if !v.SpawnedPostman then
			v.bike = ents.Create("prop_physics")
			v.bike:SetModel("models/props_junk/bicycle01a.mdl")
			v.bike:SetParent(v)
			v.bike:Activate()
			v.bike.Cannotbepicked = true
			v.bike:SetPos(v:GetPos() + v:GetAngles():Up() * 21 + v:GetAngles():Forward() * 15)
			v.bike:SetAngles(v:GetAngles())
			v.AttackTimer = CurTime()
			v.Armor = 50 -- did you know this?
			v.OrigArmor = 50 -- did you know this?
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:ManipulateBonePosition(v:LookupBone("ValveBiped.Bip01_Pelvis"),Vector(0,0,40))
			v.zmiName = "Post-zombie"
			v.zmiTopDesc = "Can throw newspaper to nearby zombies."
			v.zmiSpecial = "Throws newspaper to zombies"
			v.zmiDesc = "He got expelled from the sports for eating the pink balls: now it's trying to imitate the job that he had."
			v.zmiToughness = "Tough"
			v.zmiSpeed = "Hurried then Normal"
			v.SpawnedPostman = true
		end
		--v:SetNPCState(NPC_STATE_INVALID)
		if !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetSequence("canal5await")
		end
		for num,zom in pairs(ents.FindInSphere(v:GetPos(),500)) do
		if v.AttackTimer and v.AttackTimer <= CurTime() then
		if zom:GetClass() == "npc_zombie" and zom:GetNPCState() != NPC_STATE_DEAD and !zom:GetNWBool("IsNewspaper") and !zom:GetNWBool("IsReflect") and !zom:GetNWBool("IsMelonThrower") and !zom:GetNWBool("IsBalloon") and !zom:GetNWBool("IsPostman") and !zom:GetNWBool("IsLil") and !zom:GetNWBool("IsLilPogo") then
		v:EmitSound("weapons/slam/throw.wav",100,255,1,1)
		local news = ents.Create("prop_physics")
		news:SetModel("models/props_junk/garbage_newspaper001a.mdl")
		news:SetPos(v:GetPos()+v:GetAngles():Up()*50)
		news:PointAtEntity(zom)
		news:Spawn()
		news:GetPhysicsObject():SetVelocity(v:GetAngles():Up() * 2700 + ( news:GetPos() - zom:GetPos() ) * -50)
		v.AttackTimer = CurTime() + 5
		end
		end
		end
		--v:SetCycle(0)
		v:SetSaveValue("m_bHeadShot",true)
		if v.bike and v.bike:IsValid() then
		if v:GetEnemy() then
		--v:PointAtEntity(v:GetEnemy())
		v:SetAngles(Angle(0,v:GetAngles().y,v:GetAngles().z))
		if !v:IsOnGround() then
		v:SetVelocity(v:GetAngles():Forward() * 5)
		else
		v:SetVelocity(v:GetAngles():Forward() * 250)
		end
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0  and v.bike and v.bike:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsPostman",false)
		v:ManipulateBonePosition(v:LookupBone("ValveBiped.Bip01_Pelvis"),Vector(0,0,0))
		v.bike:Remove()
		end
	end

	if v:GetNWBool("IsReflect") then
		if !v.SpawnedRef then
			v:SetHealth(10)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetMaterial("debug/env_cubemap_model")
			v.zmiName = "Reflect Zombie"
			v.zmiTopDesc = "Sends projectiles back"
			v.zmiSpecial = "Deflects projectiles"
			v.zmiDesc = "He ate a mirror. He didn't got the ability like that pink ball."
			v.zmiToughness = "Glass-made"
			v.SpawnedRef = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		for num,proj in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if proj:GetVelocity():Length() >= 200 then
		if (!proj:IsNPC()) and !proj:IsPlayer() and proj:GetClass() != "env_laserdot" and proj:GetClass() != "physgun_beam" and proj:GetClass() != "md_zex_car" then
		--print(num,proj)
		if proj:GetClass() == "crossbow_bolt" or proj:GetClass() == "rpg_missile" or proj:GetClass() == "grenade_ar2" or proj:GetClass() == "npc_grenade_bugbait" then
		proj:SetVelocity(v:GetAngles():Forward()*500)
		else
		proj:SetVelocity(-proj:GetVelocity())
		end
		proj:SetPhysicsAttacker(v)
		if !proj:IsRagdoll() and !proj:IsWeapon() then
		proj:SetOwner(v)
		end
		if proj:GetPhysicsObject():IsValid() then
		proj:GetPhysicsObject():SetVelocity(-proj:GetPhysicsObject():GetVelocity())
		end
		end
		end
		end
		end

		if v:GetNWBool("IsBarrier") then
		if !v.SpawnedBar then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.barrier = ents.Create("prop_physics")
			v.barrier:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
			v.barrier:SetModel("models/props_junk/wood_pallet001a.mdl")
			v.barrier:SetParent(v)
			v.barrier:SetModelScale(1)
			v.barrier.Cannotbepicked = true
			v.barrier:SetParent(v)
			v.barrier:SetOwner(v)
			v.barrier:SetHealth(150)
			v.barrier:Spawn()
			v.barrier:Activate()
			v.barrier:Fire("setparentattachment","chest")
			v.zmiName = "Barrier Zombie"
			v.zmiTopDesc = "His barrier protects him from frontal attacks."
			v.zmiSpecial = nil
			v.zmiDesc = "He confused a barrier with some planks."
			v.SpawnedBar = true
		end
		if v.barrier and v.barrier:IsValid() then
		v.barrier:SetLocalAngles(Angle(-9,90,90))
		v.barrier:SetLocalPos(Vector(10,0,-10))
		end
		v:SetSaveValue("m_bHeadShot",true)
		if !v.barrier:IsValid() then
		v.barrier = nil
		v.SpawnedBar = false
		v:SetNWBool("IsBarrier",false)
		v:SetMaterial("znrm")
		end
		end

		if v:GetNWBool("IsCar") then
		if !v.SpawnedCar then
			v.car = ents.Create("md_zex_car")
			v.car:SetParent(v)
			v.car:SetPos(v:GetPos() + v:GetAngles():Up() * 21 + v:GetAngles():Forward() * 15)
			v.car:SetAngles(v:GetAngles())
			v.car.Cannotbepicked = true
			v.car:SetOwner(v)
			v.car:Spawn()
			v.car:Activate()
			v:SetModel("models/player/zombie_classic.mdl")
			v.AttackTimer = CurTime()
			v.Armor = 150 --boost
			v.OrigArmor = 150 --boost
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetPos(v:GetPos() + Vector(0,0,50))
			v:ManipulateBonePosition(v:LookupBone("ValveBiped.Bip01_Pelvis"),Vector(10,18,8))
			v.zmiName = "Car Zombie"
			v.zmiTopDesc = "His fast driving skills make a real nightmare for his enemies."
			v.zmiSpecial = "Drives a car that can squash everything."
			v.zmiDesc = "His car is just an illusion, he's walking with his legs. He's also trying to drive you mad."
			v.zmiToughness = "Tough"
			v.zmiSpeed = "Hurried"
			v.SpawnedCar = true
		end

		if noai == 0 then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		local pointat = (v:GetEnemy():GetPos()-v:GetPos()):Angle()
		local yaw = LerpAngle(FrameTime()*3,v:GetAngles(),pointat)
		v:SetAngles(Angle(0,yaw.y,0))
		end
		end

		if v:GetNPCState() == NPC_STATE_DEAD then
		v:Remove()
		if v.car and v.car:IsValid() then
		v.car:Remove()
		v.car = nil
		end
		end
		if v.car and !v.car:IsValid() then
		v:Remove()
		v.car = nil
		end
		v:SetSequence("sit")
		--v:SetNPCState(NPC_STATE_INVALID)
		v:SetCycle(0)
		v:SetKeyValue("playbackrate","0")
		v:SetSaveValue("m_bHeadShot",true)
		if noai == 0 then
		if v.car and v.car:IsValid() then
		if v:GetEnemy() then
		--v:PointAtEntity(v:GetEnemy())
		v:SetAngles(Angle(0,v:GetAngles().y,v:GetAngles().z))
		if !v:IsOnGround() then
		v:SetVelocity(v:GetAngles():Forward() * 5)
		else
		v:SetVelocity(v:GetAngles():Forward() * 250)
		end
		end
		end
		end
	end
	if v:GetNWBool("IsDigger") then
		if !v.SpawnedDig then
			v.shovel = ents.Create("prop_physics")
			v.shovel:SetModel("models/weapons/w_spade.mdl")
			v.shovel:SetParent(v)
			v.shovel:Activate()
			v.shovel.Cannotbepicked = true
			--v:SetModel("models/player/zombie_classic.mdl")
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.StartedDig = true
			v.zmiName = "Digger Zombie"
			v.zmiTopDesc = "Sneaks underground to reach his enemies."
			v.zmiSpecial = "Goes underground to then pop up."
			v.zmiDesc = 'He misunderstood the meaning of "digging to reach your dreams".'
			v.SpawnedDig = true
		end
		if noai == 1 then
		v:SetNWBool("StartedDigging",false)
		v:SetNWBool("Digging",false)
		v:SetNWBool("Digging2",false)
		v:SetNWBool("DiggingOut",false)
		else
		if !v:GetNWBool("StartedDigging") then
		timer.Simple(.1,function()
		if v and v:IsValid() then
		v:SetNWBool("StartedDigging",true)
		v:SetNWBool("Digging",true)
		end
		end)
		end


		if v:GetNWBool("Digging") and !v:GetNWBool("DiggingOut") then
		v:SetNPCState(NPC_STATE_INVALID)
		v:SetPos(v:GetPos()-Vector(0,0,.5))
		if !v:GetNWBool("Digging2") then
		if v and v:IsValid() then
		v:SetNWBool("Digging2",true)
		end
		timer.Simple(3,function()
		if v and v:IsValid() then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		v:SetPos(v:GetEnemy():GetPos()-Vector(0,0,55)+v:GetEnemy():GetAngles():Forward()*-80)
		v:SetNWBool("DiggingOut",true)
		v:SetAngles(v:GetEnemy():GetAngles())
		end
		end
		end)
		end
		end
		end
		if v:GetNWBool("DiggingOut") then
		v:SetNWBool("Digging",false)
		v:SetNWBool("Digging2",false)
		if !v:GetNWBool("DiggedOut") then
		timer.Simple(.7,function()
		if v and v:IsValid() then
		v:SetNWBool("DiggingOut",false)
		v:SetNPCState(NPC_STATE_ALERT)
		end
		end)
		end
		v:SetPos(v:GetPos()+Vector(0,0,1.5))
		for num,ent in pairs(ents.FindInSphere(v:GetPos()+Vector(0,0,30),50)) do
		if ent != v then
		ent:SetVelocity(Vector(0,0,30))
		end
		end
		end
		if v.shovel and v.shovel:IsValid() then
			bpos, bang = v:GetBonePosition(v:LookupBone("ValveBiped.Bip01_Pelvis"))
			v.shovel:SetPos(bpos + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 35 + v:GetAngles():Right() * -10)
			v.shovel:SetAngles(bang + Angle(0,180,90))
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.shovel and v.shovel:IsValid() then
		v.shovel:Remove()
		end
		v:SetSaveValue("m_bHeadShot",true)
		end

	if v:GetNWBool("IsPlasmaShield") then
		if !v.SpawnedPlasmaShield then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.SpawnedPlasmaShield = true
			v.zmiName = "Plasma Shield Zombie"
			v.zmiTopDesc = "Creates a round shield that protects stuff inside it from bullets."
			v.zmiSpecial = nil
			v.zmiDesc = "He has a serious headache for making the shield. Thus he doesn't have a brain."
			v.ShieldTime = CurTime() + 2
		end	
		if v.ShieldTime and v.ShieldTime <= CurTime() and !v.Shielding then
		v.ShieldTime = nil
		v.CanShield = true
		end
		if v.CanShield and !v.Shielding and v:GetNPCState() != NPC_STATE_DEAD then
			v.Shielding = true
			v.shieldtop = ents.Create("prop_physics")
			v.shieldtop:SetModel("models/props_phx/construct/glass/glass_dome360.mdl")
			v.shieldtop:SetPos(v:GetPos())
			v.shieldtop:SetAngles(v:GetAngles())
			v.shieldtop:SetSubMaterial(1,"models/props_combine/portalball001_sheet")
			v.shieldtop:SetModelScale(3)
			v.shieldtop:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
			v.shieldtop:Spawn()
			v.shieldtop:Activate()
			v.shieldtop:SetParent(v)
			v.shieldbot = ents.Create("prop_physics")
			v.shieldbot:SetModel("models/props_phx/construct/glass/glass_dome360.mdl")
			v.shieldbot:SetPos(v:GetPos())
			v.shieldbot:SetAngles(v:GetAngles() + Angle(0,0,180))
			v.shieldbot:SetSubMaterial(1,"models/props_combine/portalball001_sheet")
			v.shieldbot:SetModelScale(3)
			v.shieldbot:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
			v.shieldbot:Spawn()
			v.shieldbot:Activate()
			v.shieldbot:SetParent(v)
		end
		v:SetSaveValue("m_bHeadShot",true)

		if v.shieldtop and !v.shieldtop:IsValid() and v.shieldbot and v.shieldbot:IsValid() then
		v.shieldbot:TakeDamage(200,v,v)
		v.shieldbot = nil
		v.Shielding = false
		v.ShieldTime = CurTime() + 10
		v.CanShield = false
		elseif v.shieldbot and !v.shieldbot:IsValid() and v.shieldtop and v.shieldtop:IsValid() then
		v.shieldtop:TakeDamage(200,v,v)
		v.shieldtop = nil
		v.Shielding = false
		v.ShieldTime = CurTime() + 10
		v.CanShield = false
		end

		if v:GetNPCState() == NPC_STATE_DEAD then
		if v.shieldtop and v.shieldtop:IsValid() then
		v.shieldtop:Remove()
		v.shieldtop = nil
		elseif v.shieldbot and v.shieldbot:IsValid() then
		v.shieldbot:Remove()
		v.shieldbot = nil
		end
		end
		end

		if v:GetNWBool("IsRocket") then
		if !v.SpawnedRck then
			v.pitch = 0
			v.rocket = ents.Create("prop_physics")
			v.rocket:SetModel("models/props_phx/rocket1.mdl")
			v.rocket:SetParent(v)
			v.rocket:Activate()
			v.rocket:SetPos(v:GetPos() + v:GetAngles():Forward() * -10)
			v.rocket:SetModelScale(.2)
			v.rocket:SetAngles(v:GetAngles())
			v.rocket.Cannotbepicked = true
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Rocket Zombie"
			v.zmiTopDesc = "Flies in the air and explodes"
			v.zmiSpecial = "Blasts up and reaches you to then explode when hits the ground."
			v.zmiDesc = "Gravity is taking him off."
			v.zmiSpeed = "Brick-like then Rapid Flying"
			v.SpawnedRck = true
		end
		local tracedata = {}
		tracedata.start = v:GetPos()+v:GetAngles():Forward()*-50
		tracedata.endpos = v:GetPos()+v:GetAngles():Up()*75+v:GetAngles():Forward()*-50
		tracedata.filter = v
		local trace = util.TraceLine(tracedata)
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		if !v.Started then
		v.Started = true
		v:EmitSound("ambient/machines/thumper_startup1.wav")
		timer.Simple(2.5,function()
		if v and v:IsValid() and v:GetNPCState() != NPC_STATE_DEAD then
		v.Blasting = true
		v:EmitSound("ambient/machines/thumper_top.wav")
		end
		end)
		end
		end
		if !v.Blasting and v:GetEnemy() and v:GetEnemy():IsValid() then
		v:PointAtEntity(v:GetEnemy())
		v:SetAngles(Angle(0,v:GetAngles().y,0))
		end
		if v.Blasting and !v.Floating then
		v:SetVelocity(v:GetAngles():Up() * 15)
		if !v:IsOnGround() and !v.Floating then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		v.Enemypos = v:GetEnemy():GetPos()
		else
		v.Enemypos = v:GetPos()
		end
		v.Floating = true
		v:SetVelocity(v:GetAngles():Up() * 500 + v:GetAngles():Forward() * v:GetPos():Distance(v.Enemypos) / (math.pi-1))
		end
		end
		if v.Floating then
		v.pitch = math.Clamp(v.pitch + 1.5,0,180)
		v:SetAngles(Angle(v.pitch,v:GetAngles().y,0))
		end
		if v.Floating and trace.Hit and v:GetNPCState() != NPC_STATE_DEAD then
		local d = DamageInfo()
		d:SetDamage( 500 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
		util.BlastDamageInfo(d,v:GetPos(),100)
		v:Remove()
		local efdata = EffectData()
		efdata:SetOrigin(v:GetPos())
		util.Effect( "Explosion", efdata )
		if v.rocket then
		v.rocket:Remove()
		v.rocket = nil
		end
		end
		if v:Health() <= 0 then
		if v.rocket then
		v.rocket:Remove()
		v.rocket = nil
		end
		end
		if v:Health() > 0 then
		v:SetNPCState(NPC_STATE_INVALID)
		end
		v:SetSaveValue("m_bHeadShot",true)
		end

	if v:GetNWBool("IsHooker") then --totally not stolen from ow
		if !v.SpawnedHook then
			v.hook = ents.Create("prop_dynamic")
			v.hook:SetModel("models/props_junk/meathook001a.mdl")
			v.hook:SetPos(v:GetPos() + v:GetAngles():Forward() * 10 + v:GetAngles():Right() * 11 + v:GetAngles():Up() * 25)
			v.hook:SetAngles(v:GetAngles() + Angle(0,180,0))
			v.hook:SetParent(v)
			v.hook:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v.throwtimer = CurTime()
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Hook Zombie"
			v.zmiTopDesc = "Pulls his enemies away from him"
			v.zmiSpecial = "Can pull his enemies"
			v.zmiDesc = "Gazelles are my favorite animal. I hook them too."
			v.SpawnedHook = true
		end
		if v.throwtimer and v.throwtimer <= CurTime() and v:GetEnemy() and v:GetEnemy():GetPos():Distance(v:GetPos()) >= 400 then
			v.throwtimer = CurTime() + 8
			v.projhook = ents.Create("md_zex_hook")
			v.projhook:SetPos(v:GetPos() + v:GetAngles():Up() * 50 + v:GetAngles():Forward() * 50)
			v.projhook:PointAtEntity(v:GetEnemy())
			v.projhook:SetAngles(v.projhook:GetAngles() + Angle(-95,0,0))
			v.projhook:SetOwner(v)
			v.projhook:SetPhysicsAttacker(v)
			v.projhook:Spawn()
			v.projhook:Activate()
			v.projhook:GetPhysicsObject():SetVelocity(v.projhook:GetAngles():Up() * -1000)
			v:EmitSound("weapons/slam/throw.wav",500,100,1,1)
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetNPCState() == NPC_STATE_DEAD and v.hook and v.hook:IsValid() then
		v.hook:Remove()
		end
		end

	if v:GetNWBool("IsInvis") then
		if !v.SpawnedInvis then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Invisible Zombie"
			v.zmiTopDesc = "His translucent body make him really fast."
			v.zmiSpecial = "Becomes visible when attacks"
			v.zmiDesc = '"The developer forgot to give me any material. Stupid developer!", he got banned. lol'
			v.zmiSpeed = "Quick"
			v.SpawnedInvis = true
		end
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetMaterial(nil)
		v:DrawShadow(true)
		v:SetPlaybackRate(1.4)
		else
		v:SetMaterial("null")
		v:DrawShadow(false)
		if v:GetEnemy() and noai == 0 then
			v:SetPlaybackRate(5)
			if v:IsOnGround() then
				v:SetVelocity(v:GetAngles():Forward() * 350)
			end
		end
		end
		v:SetSaveValue("m_bHeadShot",true)

		end

		if v:GetNWBool("IsDisco") then
		if !v.SpawnedDisco then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.music = ents.Create("md_zex_musicentity")
			v.music:SetPos(v:GetPos())
			v.music:SetAngles(v:GetAngles())
			v.music:SetParent(v)
			v.music:Spawn()
			v.zmiName = "Disco Zombie"
			v.zmiTopDesc = "Speeds up nearby zombies."
			v.zmiSpecial = "Makes nearby zombies move and attack fast."
			v.zmiDesc = "Dances on the fact that he will get the brains. But no girlfriend."
			v.zmiToughness = "Rapid"
			v.SpawnedDisco = true
		end
		v:SetMaterial("models/shadertest/vertexlitselfillummaskenvmaptex")
		v:SetSaveValue("m_bHeadShot",true)
		if noai == 0 then
		for num,zomb in pairs(ents.FindInSphere(v:GetPos(),300)) do
		if zomb:GetClass() == "npc_zombie" or zomb:GetClass() == "npc_zombie_torso" or zomb:GetClass() == "npc_fastzombie" or zomb:GetClass() == "npc_poisonzombie" then
		if !zomb:GetNWBool("IsGiant") and !zomb:GetNWBool("IsSummoner") and !zomb:GetNWBool("IsKing") then
		if !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		zomb:SetPlaybackRate(4)
		else
		zomb:SetPlaybackRate(3)
		end
		if zomb:GetSequenceActivity(v:GetSequence()) == ACT_WALK then
		if zomb:IsOnGround() then
		zomb:SetVelocity(zomb:GetAngles():Forward()*140)
		else
		zomb:SetVelocity(zomb:GetAngles():Forward()*5)
		end
		end
		end
		end
		end
		end
		end

		if v:GetNWBool("IsBird") then
		if !v.SpawnedBird then
			v.ripbird = true
			timer.Simple(.1,function()
			v:SetPos(v:GetPos() + Vector(0,0,70))
			v.ripbird = false
			end)
			v.bird = ents.Create("prop_physics")
			v.bird:SetModel("models/pigeon.mdl")
			v.bird:SetParent(v)
			v.bird:SetPos(v:GetPos() + v:GetAngles():Forward() * -0 + v:GetAngles():Up() * 39)
			v.bird:SetAngles(v:GetAngles() + Angle(-90,0,0))
			v.bird.hp = 300
			v.bird:SetModelScale(3)
			v.bird:Spawn()
			v.bird:SetSequence("fly01")
			v.bird:SetPlaybackRate(.3)
			v.bird.Cannotbepicked = true
			v.bird:Activate()
			v.bird:SetModelScale(3)
			--v.balloon:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Bird Zombie"
			v.zmiTopDesc = "Flies over his enemies."
			v.zmiSpecial = "Can fly up and down for not get hit from attacks"
			v.zmiDesc = "Forgot how to say 'Pigeon' so he calls it 'Bird'."
			v.zmiSpeed = "Flying"
			v.SpawnedBird = true
		end
		v.bird:SetCycle(v.bird:GetCycle()+0.01)
		v:SetSaveValue("m_bHeadShot",true)
		if !v.bird:IsValid() and !v.ripbird then
		v.ripbird = true
		end

		if !v.ripbird then
		if v:GetEnemy() then
		v:PointAtEntity(v:GetEnemy())
		end
		v:SetAngles(Angle(90,v:GetAngles().y,v:GetAngles().z))
		local tracedata = {}
		tracedata.start = v:GetPos()
		tracedata.endpos = v:GetPos()+(v:GetAngles():Forward()*150)
		tracedata.filter = v
		local trace = util.TraceLine(tracedata)
		if trace.Hit then
		v.Velup = Vector(0,0,9)
		else 
		v.Velup = Vector(0,0,0)
		--v:SetVelocity(Vector(0,0,15))
		end	
		local tracedata2 = {}
		tracedata2.start = v:GetPos()
		tracedata2.endpos = v:GetPos()+(v:GetAngles():Forward()*50)
		tracedata2.filter = v
		local trace2 = util.TraceLine(tracedata2)
		if trace2.Hit then
		v.Velup = Vector(0,0,12)
		end
		for c,en in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if en and en:IsValid() and v:Disposition(en) == D_HT and !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetSchedule(SCHED_MELEE_ATTACK1)
		end
		end
		v:SetVelocity(v.Velup + v:GetAngles():Up() * .2)
		if v:GetNPCState() == NPC_STATE_DEAD and v.bird:IsValid() then
		v.bird:TakeDamage(100)	
		end
		end
		end

		if v:GetNWBool("IsBox") then
		if !v.SpawnedBox then
			v.box = ents.Create("prop_physics")
			v.box:SetModel("models/props_junk/cardboard_box001a.mdl")
			v.box:SetModelScale(0.7)
			v.box:SetParent(v)
			v.box:Activate()
			v.box.Cannotbepicked = true
			v.box:Fire("setparentattachment","head")
			v.Armor = 120
			v.OrigArmor = 120
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Box-head Zombie"
			v.zmiTopDesc = "Wears stupidity on his head to give him more protection."
			v.zmiSpecial = nil
			v.zmiDesc = "Doesn't know how to talk. Yet."
			v.zmiToughness = "Resistant"
			v.SpawnedBox = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.box and v.box:IsValid() then
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0  and v.box and v.box:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsBox",false)
		ArmorGib("models/props_junk/cardboard_box001a.mdl",1,true,v.box,v,true)
		v.box:Remove()
		v.box = nil
		end
		end


		if v:GetNWBool("IsFlamenco") then
		if !v.SpawnedFlamenco then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.dancetime = CurTime() + .5
			v.zmiName = "Flamenco Zombie"
			v.zmiTopDesc = "Dodges projectiles using his dancing moves."
			v.zmiSpecial = "Moves left and right randomly"
			v.zmiDesc = '"Wanna dance?" asks. Still nobody dances with him.'
			v.zmiSpeed = "Strafe"
			v.SpawnedFlamenco = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.dancetime and v.dancetime <= CurTime() then
		v.dancetime = CurTime() + .5
		v:EmitSound("Zombie.AttackMiss")
		if noai == 0 then
		local rndm = math.random(1,2)
		if rndm == 1 then
		if v:IsOnGround() then
		v:SetVelocity(v:GetVelocity() + v:GetAngles():Right() * 3000)
		else
		v:SetVelocity(v:GetVelocity() + v:GetAngles():Right() * 500)
		end
		elseif rndm == 2 then
		if v:IsOnGround() then
		v:SetVelocity(v:GetVelocity() + v:GetAngles():Right() * -3000)
		else
		v:SetVelocity(v:GetVelocity() + v:GetAngles():Right() * -500)
		end
		end
		end
		end
		end

		if v:GetNWBool("IsElectric") then
		if !v.SpawnedElec then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.SpawnedElec = true
			v.zmiName = "Electric Zombie"
			v.zmiTopDesc = "Deals little damage to nearby enemies."
			v.zmiSpecial = "Does little damage when near"
			v.zmiDesc = "Breaking news: This entity is bugged out because of the effects, causing crashes or damage to victims."
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetNPCState() != NPC_STATE_DEAD then
		for num,en in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if en:IsPlayer() or (en:IsNPC() and en:GetClass() != "npc_zombie" and en:GetClass() != "npc_zombie_torso" and en:GetClass() != "npc_fastzombie" and en:GetClass() != "npc_poisonzombie") then
		local d = DamageInfo()
		d:SetDamage( .05 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_DISSOLVE )
		en:TakeDamageInfo( d )
		end
		end
		end
		end

		if v:GetNWBool("IsDino") then
		if !v.SpawnedTrex then
			v:SetModel("models/ZEX/dromaeo.mdl")
			v:SetBodygroup(1,1)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Zombie dinosaur"
			v.zmiTopDesc = "Has increased attack speed."
			v.zmiSpecial = nil
			v.zmiDesc = '"They forgot about me."'
			v.SpawnedTrex = true
		end

		if !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetPlaybackRate(2)
		if noai == 0 and v:GetEnemy() then
		v:SetVelocity(v:GetAngles():Forward()*30)
		end
		end

		v:SetSaveValue("m_bHeadShot",true)

		end


		if v:GetNWBool("IsMutated") then
		if !v.SpawnedMutated then
			timer.Simple(0.001,function()
			v:SetModel("models/ZEX/crawler.mdl")
			end)
			v:SetHealth(250)
			v:SetBodygroup(1,1)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Mutated Zombie"
			v.zmiTopDesc = "His big body gives him more protection that a regular zombie."
			v.zmiSpecial = nil
			v.zmiDesc = "Scares and eats brain at the same time."
			v.zmiToughness = "Resistant"
			v.SpawnedMutated = true
		end

		for num,en in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if en and en:IsValid() and v:Disposition(en) == D_HT and en == v:GetEnemy() then
		if !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetSchedule(SCHED_MELEE_ATTACK1)
		v:EmitSound("Zombie.Attack")
		timer.Simple(.5,function()
		if v and v:IsValid() and en and en:IsValid() and v:GetNPCState() != NPC_STATE_DEAD then
		if en:GetPos():Distance(v:GetPos()) < 120 then
		local d = DamageInfo()
		d:SetDamage( 25 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_SLASH + DMG_CLUB )
		en:TakeDamageInfo( d )
		v:EmitSound("Zombie.AttackHit")
		else
		v:EmitSound("Zombie.AttackMiss")
		end
 		end
		end)
		end
		end
		end

		v:SetSaveValue("m_bHeadShot",true)

		end

		if v:GetNWBool("IsFoodFight") then
		if !v.SpawnedFF then
			v.melon = ents.Create("prop_physics")
			v.melon:SetModel("models/props_junk/watermelon01.mdl")
			v.melon:SetParent(v)
			v.melon:SetModelScale(1.2)
			v.melon:Activate()
			v.melon.Cannotbepicked = true
			v.melon:Fire("setparentattachment","head")
			v.Armor = 200
			v.OrigArmor = 200
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Food fight Zombie"
			v.zmiTopDesc = "His melon gives him some more bits of protection than a bucket zombie."
			v.zmiSpecial = nil
			v.zmiDesc = "He doesn't love melons. His head got stuck when trying to eat one."
			v.zmiToughness = "Resistant"
			v.SpawnedFF = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.melon and v.melon:IsValid() then
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0  and v.melon and v.melon:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsFoodFight",false)
		ArmorGib("models/props_junk/watermelon01.mdl",1,true,v.melon,v,true)
		v.melon:Remove()
		v.melon = nil
		end
		end

		if v:GetNWBool("IsHologram") then
		if !v.SpawnedHolo then
			v.emitter = ents.Create("prop_physics")
			v.emitter:SetModel("models/props_vehicles/truck001a.mdl")
			v.emitter:SetModelScale(.1)
			v.emitter:DrawShadow(false)
			v.emitter:SetPos(v:GetPos() + Vector(0,0,5))
			v.emitter:SetAngles(v:GetAngles())
			v.emitter:SetParent(v)
			v.emitter:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER)
			v.emitter:Spawn()
			v.emitter:Activate()
			v.emitter.Cannotbepicked = true
			v.emitter.hp = 10
			v:SetMaterial("models/debug/debugwhite")
			v:SetColor(Color(102,178,255,127.5))
			v:SetRenderMode( RENDERMODE_TRANSALPHA )
			v:ManipulateBonePosition(v:LookupBone("ValveBiped.Bip01_Pelvis"),Vector(0,0,20))
			v:SetHealth(30)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Hologram Zombie"
			v.zmiTopDesc = "His projected body makes him invincible, unless you destroy... the projector...?"
			v.zmiSpecial = "Projectiles pass through him"
			v.zmiDesc = "After 5 years of pain, he became a toy truck."
			v.zmiToughness = "Weak"
			v.SpawnedHolo = true
		end
		v:SetCollisionGroup(COLLISION_GROUP_VEHICLE_CLIP)
		v:SetSaveValue("m_bHeadShot",true)
		if v.emitter and !v.emitter:IsValid() then
		v:TakeDamage(255)
		end
		end
		if v:GetNWBool("IsFat") then
		if !v.SpawnedFat then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.EatMod = 1
			v.zmiName = "Fat Zombie"
			v.zmiTopDesc = "Eats nearby projectiles."
			v.zmiSpecial = "Becomes wider on eating projectiles to then die creating a ugly and slowing blood pool."
			v.zmiDesc = "Grenades taste like toasted bread, says."
			v.zmiToughness = "Normal then Regenerating"
			v.SpawnedFat = true
		end
		if v:GetNPCState() != NPC_STATE_DEAD then
		for num,prop in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if !prop:IsNPC() and !prop:IsPlayer() and !prop:IsWeapon() and prop:GetClass() != "manipulate_bone" and prop:GetClass() != "physgun_beam" and !prop.Cannotbepicked and string.sub(prop:GetClass(),0,3) != "env" and string.sub(prop:GetClass(),0,4) != "func" and string.sub(prop:GetClass(),0,4) != "info" and string.sub(prop:GetClass(),0,7) != "trigger" and string.sub(prop:GetClass(),0,5) != "point" and string.sub(prop:GetClass(),0,9) != "predicted" and string.sub(prop:GetClass(),0,6) != "md_zex" then
		prop:Remove()
		v.EatMod = v.EatMod + 1
		v.Eated = true
		v.Eated2 = false
		v:EmitSound("NPC_Barnacle.FinalBite")
		end
		end
		if v.EatMod and v.EatMod > 1 then
		--v:SetPlaybackRate(math.Clamp(1-v.EatMod/12,0.25,2))
		if !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		--v:SetVelocity(v:GetAngles():Forward()*-v.EatMod*2.8)
		end
		if v.Eated and !v.Eated2 then
		v.Eated = false
		v.Eated2 = true
		v:ManipulateBoneScale(v:LookupBone("ValveBiped.Bip01_Spine"),Vector(1,1+v.EatMod/100,1+v.EatMod/30))
		v:SetHealth(v:Health()+20)
		if v.EatMod == 50 then
		v:TakeDamage(10000000)
		end
		end
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and !v.dead then
		v.dead = true
		v:EmitSound("physics/flesh/flesh_bloody_break.wav")
		timer.Create(v:EntIndex().."fatdeath",.1,15,function()
		effectdata = EffectData()
		effectdata:SetOrigin(v:GetPos())
		util.Effect( "VortDispel", effectdata )
		for nm, ply in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if ply:IsPlayer() then
		ply.Fatslow = true 
		timer.Simple(2,function() ply.Fatslow = false end)
		end
		end
		end)
		end
		v:SetSaveValue("m_bHeadShot",true)
		end	

	if v:GetNWBool("IsWB") then
		if !v.SpawnedWB then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.Wheelbarrow = ents.Create("prop_physics")
			v.Wheelbarrow:SetModel("models/props_junk/Wheebarrow01a.mdl")
			v.Wheelbarrow:SetPos(v:GetPos()+v:GetAngles():Forward()*40+v:GetAngles():Up()*18)
			v.Wheelbarrow:SetAngles(v:GetAngles())
			v.Wheelbarrow:SetParent(v)
			v.Wheelbarrow:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v.Wheelbarrow:Spawn()
			v.pot1 = ents.Create("prop_physics")
			v.pot1:SetModel("models/props_junk/terracotta01.mdl")
			v.pot1:SetPos(v:GetPos()+v:GetAngles():Forward()*40+v:GetAngles():Up()*25)
			v.pot1:SetAngles(v:GetAngles() + Angle(0,0,45))
			v.pot1:SetParent(v)
			v.pot1:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v.pot1:Spawn()
			v.pot2 = ents.Create("prop_physics")
			v.pot2:SetModel("models/props_junk/terracotta01.mdl")
			v.pot2:SetPos(v:GetPos()+v:GetAngles():Forward()*52+v:GetAngles():Up()*25)
			v.pot2:SetAngles(v:GetAngles() + Angle(0,0,-45))
			v.pot2:SetParent(v)
			v.pot2:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v.pot2:Spawn()
			v.zmiName = "Wheel barrow Zombie"
			v.zmiTopDesc = "Has increased speed and gives flower pots to zombies."
			v.zmiSpecial = "Gives flower pots to 2 zombies"
			v.zmiDesc = "He had the brain of Brian, his gardener friend."
			v.zmiToughness = "Hurried"
			v.SpawnedWB = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetEnemy() then
		if v:IsOnGround() then
		v:SetVelocity(v:GetAngles():Forward()*50)
		else
		v:SetVelocity(v:GetAngles():Forward()*10)
		end
		end
		end

		if v:GetNWBool("IsSkull") then
		if !v.SpawnedSkull then
			v.skull = ents.Create("prop_physics")
			v.skull:SetModel("models/Gibs/HGIBS.mdl")
			v.skull:SetParent(v)
			v.skull:SetModelScale(2.5)
			v.skull:Activate()
			v.skull.Cannotbepicked = true
			v.skull:Fire("setparentattachment","head")
			v.Armor = 300
			v.OrigArmor = 300
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Skull Zombie"
			v.zmiTopDesc = "His skeleton's skull gives him a lot more protection than a bucket zombie."
			v.zmiSpecial = nil
			v.zmiDesc = "He stole antique traces of zombies' 'Brain master'."
			v.zmiToughness = "Armored"
			v.SpawnedSkull = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.skull and v.skull:IsValid() then
		v.skull:SetLocalPos(Vector(0,-3,0))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0  and v.skull and v.skull:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsSkull",false)
		ArmorGib("models/gibs/hgibs.mdl",2.5,true,v.skull,v,false)
		v.skull:Remove()
		v.skull = nil
		end
		end
		if v:GetNWBool("IsGrave") then
		if !v.SpawnedGrave then
			v.body = ents.Create("prop_physics")
			v.body:SetModel("models/player/charple.mdl")
			v.body:SetParent(v)
			v.body:AddEffects(EF_BONEMERGE)
			v.body.Cannotbepicked = true
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.GraveTimer = CurTime() + 3
			v.zmiName = "Grave Zombie"
			v.zmiTopDesc = "Has abilities to create gravestones."
			v.zmiSpecial = nil
			v.zmiDesc = "Looks like he got burned, thing is, he ate his skin, with the muscles becoming black because of the infected blood."
			v.SpawnedGrave = true
		end
		v:SetColor(Color(255,255,255,0))
		v:SetRenderMode( RENDERMODE_TRANSALPHA )
		v:SetSpawnEffect(false)
		v:SetSaveValue("m_bHeadShot",true)
		if v:IsOnGround() and v:GetGroundEntity() == Entity(0) and v:GetNPCState() != NPC_STATE_DEAD and v.GraveTimer and v.GraveTimer <= CurTime() then
		v.GraveTimer = CurTime() + 9
		if !ents.FindByClass("md_zex_gravestone")[3] then
		local grave = ents.Create("md_zex_gravestone")
		grave:SetPos(v:GetPos() + Vector(math.random(30,70),math.random(30,70),20))
		grave:SetAngles(v:GetAngles())
		grave:Spawn()
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.body and v.body:IsValid() then
		v.body:Remove()
		v.body = nil
		end
		end

		if v:GetNWBool("IsStone") then
		if !v.SpawnedStone then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetHealth(800)
			v.zmiName = "Stone Zombie"
			v.zmiTopDesc = "His body, made of stone, allows him to survive more attacks, in exchange for speed."
			v.zmiSpecial = nil
			v.zmiDesc = "He sprayed himself with instant cement."
			v.zmiToughness = "Supreme"
			v.zmiSpeed = "Blocked"
			v.SpawnedStone = true
		end
		v:SetMaterial("metal6")
		v:SetSaveValue("m_bHeadShot",true)
		v:SetPlaybackRate(0.5)
		if v:GetSequenceActivity(v:GetSequence()) == ACT_WALK then
		v:SetVelocity(v:GetAngles():Forward()*-5)
		end
		end

		if v:GetNWBool("IsTwirl") then
		if !v.SpawnedTwirl then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Twirl Zombie"
			v.zmiTopDesc = "Bounces up and down and twirls to deal damage"
			v.zmiSpecial = "Does constant damage near enemies while twirling"
			v.zmiDesc = "Looks like his auto 180 bind didn't work."
			v.zmiSpeed = "Rapid Hopping"
			v.SpawnedTwirl = true
		end
		if noai == 0 then
		if v:GetNPCState() != NPC_STATE_DEAD then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		if v:IsOnGround() then
		v:SetVelocity( 1000 * (v:GetEnemy():LocalToWorld(v:GetEnemy():OBBCenter()) - v:GetPos()):GetNormalized() )
		else
		v:SetVelocity( 5 * (v:GetEnemy():LocalToWorld(v:GetEnemy():OBBCenter()) - v:GetPos()):GetNormalized() )
		end
		for num,en in pairs(ents.FindInSphere(v:GetPos(),50)) do
		if ((en:IsNPC() or en:IsPlayer()) and v:Disposition(en) == D_HT) then
		local d = DamageInfo()
		d:SetDamage( .1 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_SLASH )
		en:TakeDamageInfo(d)
		end
		end
		end
		if v:IsOnGround() then
		v:SetVelocity(v:GetAngles():Up()*50)
		end
		v:SetAngles(v:GetAngles() + Angle(0,30,0))
		end
		end
		v:SetSaveValue("m_bHeadShot",true)
		end	

		if v:GetNWBool("IsAcid") then
		if !v.SpawnedAcid then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Acid Zombie"
			v.zmiTopDesc = "His attacks are poisoned"
			v.zmiSpecial = "His attacks deal multiple damage"
			v.zmiDesc = "He's one of those toxic children. But he's adult... now."
			v.SpawnedAcid = true
		end
		v:SetColor(Color(0,255,0))
		v:SetSaveValue("m_bHeadShot",true)
		end

		if v:GetNWBool("IsBucket2") then
		if !v.SpawnedBck then
			v.bucket = ents.Create("prop_physics")
			v.bucket:SetModel("models/props_c17/metalPot001a.mdl")
			v.bucket:SetParent(v)
			v.bucket:Activate()
			v.bucket.Cannotbepicked = true
			v.bucket:Fire("setparentattachment","head")
			v.HadBucket = true
			v.Armor = 225
			v.OrigArmor = 225
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Cooking Pot Zombie"
			v.zmiTopDesc = "Carries cooking items for more protection."
			v.zmiSpecial = nil
			v.zmiDesc = "He loves cooking brains, adding salad, mustard and strawberry ice cream."
			v.zmiToughness = "Armored"
			v.SpawnedBck = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.bucket and v.bucket:IsValid() then
		v.bucket:SetLocalAngles(Angle(30,90,180))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0  and v.bucket and v.bucket:IsValid()) then
		v:SetMaterial("znrm")
		v:SetNWBool("IsBucket2",false)
		ArmorGib("models/props_c17/metalPot001a.mdl",1,true,v.bucket,v,false)
		v.bucket:Remove()
		v.bucket = nil
		end
		end

		if v:GetNWBool("IsCrate2") then
		if !v.SpawnedCrt then
			v.crate = ents.Create("prop_physics")
			v.crate:SetModel("models/props_junk/wood_crate002a.mdl")
			v.crate:SetPos(v:GetPos() + v:GetAngles():Forward() * -19 + v:GetAngles():Up() * 20)
			v.crate:SetAngles(v:GetAngles())
			v.crate:SetParent(v)
			v.crate:Spawn()
			v.crate.Cannotbepicked = true
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Large Crate Zombie"
			v.zmiTopDesc = "Carries a big crate with a ton of zombies inside."
			v.zmiSpecial = "Unleashes twelve lil' zombies if attacks or dies"
			v.zmiDesc = "This time, the joke killed way more victims."
			v.SpawnedCrt = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if !v.crate:IsValid() and v:IsValid() and !v.CrateDestroyed then
		v.CrateDestroyed = true
		v:SetMaterial("znrm")
		v:SetNWBool("IsCrate2",false)
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 75,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -75,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 50,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -50,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 25,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -25,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -28 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 75,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -28 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -75,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -28 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 50,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -28 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -50,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -28 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * 25,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * -28 + v:GetAngles():Up() * 20 + v:GetAngles():Right() * -25,v:GetAngles(),nil,nil,"zlil",false,nil,v,{},{"StunBrief"})
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.crate and v.crate:IsValid() then
		v.crate:TakeDamage(1000000)
		v.crate:Remove()
		end
		end
		if v:GetNWBool("IsLilHorse") then
		if !v.Spawned then
			v:SetModelScale(.7)
			v:SetHealth(25)
			v.horse = ents.Create("prop_physics")
			v.horse:SetModel("models/balloons/balloon_dog.mdl")
			v.horse:SetPos(v:GetPos())
			v.horse:SetAngles(v:GetAngles())
			v.horse:SetParent(v)
			v.horse:SetModelScale(1.5)
			v.horse:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			v.horse:Spawn()
			v.horse.Cannotbepicked = true
			v.horse:SetColor(Color(math.random(128,255),math.random(128,255),math.random(128,255)))
			v:ManipulateBonePosition(v:LookupBone("ValveBiped.Bip01_Pelvis"),Vector(0,0,15))
			v.zmiName = "Lil' Horse rider Zombie"
			v.zmiTopDesc = "Rides a balloon horse that hops around"
			v.zmiSpecial = nil
			v.zmiDesc = "It's a dog balloon, not a horse balloon. The developer says so."
			v.zmiToughness = "Weak"
			v.zmiSpeed = "Rapid"
			v.Spawned = true
		end
		v:SetNPCState(NPC_STATE_ALERT)
		v.OriginalSize = .7
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetPlaybackRate(1)
		else
		if v:GetEnemy() then
		v:SetPlaybackRate(5)
		end
		if v:GetEnemy() then
			if v:IsOnGround() then
				if noai == 1 then
				v:SetVelocity(Vector(0,0,10))
				else
				v:SetVelocity(v:GetAngles():Forward() * 150 + Vector(0,0,25))
				end
			end
		end
		end
	if v:Health() <= 0 and v.horse and v.horse:IsValid() then
	v.horse:Remove()
	v.horse = nil
	end
	v:SetBodygroup(1,0)
	v:SetSaveValue("m_fIsHeadless",true)
	v:SetSaveValue("m_bHeadShot",true)
	end
		if v:GetNWBool("IsDancer") then
		if !v.SpawnedDancer then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Dancer Zombie"
			v.zmiTopDesc = "His dancing moves summones 4 standard zombies."
			v.zmiSpecial = "Summons 4 zombies near him"
			v.zmiDesc = 'His afro is just a black colored cotton ball.'
			v.head = ents.Create("prop_physics")
			v.head:SetModel("models/XQM/Rails/gumball_1.mdl")
			v.head:SetParent(v)
			v.head:SetModelScale(0.6)
			v.head:Activate()
			v.head:SetColor(Color(0,0,0,255))
			v.head.Cannotbepicked = true
			v.SpawnTime = CurTime() + 2
			v.SpawnedDancer = true
		end
		if v.head and v.head:IsValid() then
			bpos, bang = v:GetBonePosition(v:LookupBone("ValveBiped.HC_Body_Bone"))
			v.head:SetPos(bpos + v:GetAngles():Forward() * -12 + v:GetAngles():Right() * 1 + v:GetAngles():Up() * 2)
			v.head:SetAngles(bang + Angle(0,0,-90))
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.head and v.head:IsValid() then
		v.head:Remove()
		v.head = nil
		end

		if v.SpawnTime and v.SpawnTime <= CurTime() and v:GetNPCState() != NPC_STATE_DEAD and noai == 0 then
		v.SpawnTime = CurTime() + 15
		if !v.zomb1 then
		v.zomb1 = ents.Create("npc_zombie")
		v.zomb1:SetMaterial("znrm")
		v.zomb1:SetPos(v:GetPos() + v:GetAngles():Forward()*35 + v:GetAngles():Up()*30)
		v.zomb1:SetAngles(v:GetAngles())
		v.zomb1:Spawn()
		end
		if !v.zomb2 then
		v.zomb2 = ents.Create("npc_zombie")
		v.zomb2:SetMaterial("znrm")
		v.zomb2:SetPos(v:GetPos() + v:GetAngles():Forward()*-35 + v:GetAngles():Up()*30)
		v.zomb2:SetAngles(v:GetAngles())
		v.zomb2:Spawn()
		end
		if !v.zomb3 then
		v.zomb3 = ents.Create("npc_zombie")
		v.zomb3:SetMaterial("znrm")
		v.zomb3:SetPos(v:GetPos() + v:GetAngles():Right()*35 + v:GetAngles():Up()*30)
		v.zomb3:SetAngles(v:GetAngles())
		v.zomb3:Spawn()
		end
		if !v.zomb4 then
		v.zomb4 = ents.Create("npc_zombie")
		v.zomb4:SetMaterial("znrm")
		v.zomb4:SetPos(v:GetPos() + v:GetAngles():Right()*-35 + v:GetAngles():Up()*30)
		v.zomb4:SetAngles(v:GetAngles())
		v.zomb4:Spawn()
		end
		end

		if v.zomb1 and v.zomb1:IsValid() and v.zomb1:GetNPCState() == NPC_STATE_DEAD then
		v.zomb1 = nil
		end
		if v.zomb2 and v.zomb2:IsValid() and v.zomb2:GetNPCState() == NPC_STATE_DEAD then
		v.zomb2 = nil
		end
		if v.zomb3 and v.zomb3:IsValid() and v.zomb3:GetNPCState() == NPC_STATE_DEAD then
		v.zomb3 = nil
		end
		if v.zomb4 and v.zomb4:IsValid() and v.zomb4:GetNPCState() == NPC_STATE_DEAD then
		v.zomb4 = nil
		end

		if v:GetNPCState() == NPC_STATE_DEAD then
		if v.zomb1 and v.zomb1:IsValid() then
		v.zomb1:TakeDamage(10)
		end
		if v.zomb2 and v.zomb2:IsValid() then
		v.zomb2:TakeDamage(10)
		end
		if v.zomb3 and v.zomb3:IsValid() then
		v.zomb3:TakeDamage(10)
		end
		if v.zomb4 and v.zomb4:IsValid() then
		v.zomb4:TakeDamage(10)
		end
		end

		v:SetSaveValue("m_bHeadShot",true)
		end

		if v:GetNWBool("IsHeal") then
		if !v.SpawnedHeal then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Heal Zombie"
			v.zmiTopDesc = "Regenerates health to nearby zombies."
			v.zmiSpecial = "Heals other zombies by 5%."
			v.zmiDesc = "The support class is the best class. Cit MariuDank"
			v.HealTime = CurTime() + 1
			v.SpawnedHeal = true
		end
		if noai == 0 then
		if v:GetNPCState() != NPC_STATE_DEAD then
		if v.HealTime and v.HealTime <= CurTime() then
		v.HealTime = CurTime() + 1
		for num,zomb in pairs(ents.FindInSphere(v:GetPos(),350)) do
		if zomb:EntIndex() != v:EntIndex() and (zomb:GetClass() == "npc_zombie" or zomb:GetClass() == "npc_zombie_torso" or zomb:GetClass() == "npc_fastzombie" or zomb:GetClass() == "npc_poisonzombie") then
		zomb:SetHealth(zomb:Health()+5)
		end
		end
		end
		end
		end
		v:SetSaveValue("m_bHeadShot",true)
		end

		if v:GetNWBool("IsGhost") then
		if !v.SpawnedGhost then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Ghost Zombie"
			v.zmiTopDesc = "Becomes a ghost with more health."
			v.zmiSpecial = "After death becomes a ghost."
			v.zmiDesc = '"When I die, I have the ability to respawn... once, then the button breaks."'
			v.zmiToughness = "Normal then Tough"
			v.HealTime = CurTime() + 1
			if v:GetNWBool("IsGhost2") then
			local ed = EffectData()
			ed:SetOrigin( v:GetPos() )
			ed:SetEntity( v )
			util.Effect( "md_zex_portalspawn2", ed, true, true )
			v:SetHealth(150)
			v:SetKeyValue( "spawnflags", "644" )
			local zombie_name = "zombie" .. v:EntIndex()
			v:SetName( zombie_name )
			v:Fire( "AddOutput", "OnDamaged " .. zombie_name .. "_wake_seq:BeginSequence::0:1", 0 )
			v.zombie_seq = ents.Create( "scripted_sequence" )
			v.zombie_seq:SetName( zombie_name .. "_wake_seq" )
			v.zombie_seq:SetKeyValue( "spawnflags", "624" )
			v.zombie_seq:SetKeyValue( "m_iszEntity", zombie_name )
			v.zombie_seq:SetKeyValue( "m_iszIdle", "slump_b" )
			v.zombie_seq:SetKeyValue( "m_iszPlay", "slumprise_a_attack" )
			v.zombie_seq:SetPos( v:GetPos() )
			v.zombie_seq:SetAngles( v:GetAngles() )
			v.zombie_seq:Spawn()
			v.zombie_seq:Activate()
			v.zombie_seq:SetParent( v )
			v.zombie_seq:Fire( "BeginSequence", "", 0 )
		end
			v.SpawnedGhost = true
		end
		if v:GetNWBool("IsGhost2") then
		v:SetColor(Color(255,0,255,175))
		v:SetMaterial("models/debug/debugwhite")
		v:SetRenderMode(RENDERMODE_TRANSALPHA)
		end
		if v:GetNPCState() == NPC_STATE_DEAD then
		if !v.Dead and !v:GetNWBool("IsGhost2") then
		v.Dead = true
		v.ghost = CreateZombie("npc_zombie",v:GetPos(),v:GetAngles(),nil,nil,"zghost",false,nil,v,{"IsGhost2"})
		end
		end
		v:SetSaveValue("m_bHeadShot",true)
		end

		if v:GetNWBool("IsRobber") then
		if !v.SpawnedRob then
		v:SetBodygroup(1,0)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v.fakebody = ents.Create("prop_dynamic")
		v.fakebody:SetModel("models/Zombie/Classic.mdl")
		v.fakebody:Spawn()
		v.fakebody:SetPos(v:GetPos())
		v.fakebody:SetAngles(v:GetAngles() + Angle(50,0,0))
		v.fakebody:SetParent(v)
		v.heli = ents.Create("prop_dynamic")
		v.heli:SetModel("models/Combine_Helicopter.mdl")
		v.heli:Spawn()
		v.heli:SetPos(v:GetPos() + Vector(0,0,50) + v:GetAngles():Forward()*-20)
		v.heli:SetAngles(v.fakebody:GetAngles() + Angle(-130,0,0))
		v.heli:SetParent(v.fakebody)
		v.heli:SetModelScale(.2)
		v.zmiName = "Robber Zombie"
		v.zmiTopDesc = "Grabs victims and throws them in air."
		v.zmiSpecial = nil
		v.zmiDesc = "Did a lesson of bungee jumping for $16.99, obviously stolen from a bank."
		v.zmiSpeed = "Brick-like"
		v:SetNWFloat("ZPos",250)
		v.SpawnedRob = true
		end
		v:SetPlaybackRate(0)
		if v.fakebody and v.fakebody:IsValid() then
		v.fakebody:SetSequence("canal5await")
		v.fakebody:SetPlaybackRate(1)
		end
		if v.heli and v.heli:IsValid() then
		v.heli:SetSequence("idle")
		v.heli:SetPlaybackRate(1)		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetNPCState() != NPC_STATE_DEAD then
		v:SetNPCState(NPC_STATE_INVALID)
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		if v:GetEnemy() and !v:GetEnemy():IsValid() then v:Remove() end
		v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER)
		v:DrawShadow(false)
		v:SetMaterial("null")
		if v.fakebody and v.fakebody:IsValid() then
		v.fakebody:SetMaterial(nil)
		end
		v:SetAngles(Angle(0,v:GetAngles().y,0))
		if !v:GetNWBool("GoingToTake2") then
		v:SetPos(v:GetEnemy():GetPos()+Vector(0,0,v:GetNWFloat("ZPos")))
		v:SetNWFloat("ZPos",math.Clamp(v:GetNWFloat("ZPos") - 4,95,250))
		end
		if v:GetNWBool("GoingToTake2") then
		v:SetPos(v:GetEnemy():GetPos()+Vector(0,0,v:GetNWFloat("ZPos")))
		v:SetNWFloat("ZPos",math.Clamp(v:GetNWFloat("ZPos") + 4,95,250))
		end
		v:SetSequence(v:LookupSequence("canal5await"))
		v:SetPlaybackRate(0)
		else
		v:SetNWFloat("ZPos",250)
		v:SetNWBool("GoingToTake",false)
		v:SetNWBool("GoingToTake2",false)
		v:DrawShadow(true)
		v:SetMaterial(nil)
		if v.fakebody and v.fakebody:IsValid() then
		v.fakebody:SetMaterial("null")
		end
		v:SetAngles(Angle(0,v:GetAngles().y,0))
		end
		if v:GetNWFloat("ZPos") <= 95 and !v:GetNWBool("GoingToTake") then
		v:SetNWBool("GoingToTake",true)
		v:EmitSound("npc/zombie/zo_attack1.wav")
		timer.Simple(2,function()
		if v and v:IsValid() then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		v:SetNWBool("GoingToTake2",true)
		v:GetEnemy():SetPos(v:GetEnemy():GetPos() + Vector(0,0,2))
		if v:GetEnemy():IsNPC() then
		local d = DamageInfo()
		d:SetDamage(10)
		d:SetAttacker(v)
		d:SetInflictor(v)
		d:SetDamageType(DMG_SLASH)
		v:GetEnemy():TakeDamageInfo(d)
		end
		end
		end
		end)
		end
		if v:GetNWBool("GoingToTake2") then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		v:GetEnemy():SetVelocity(Vector(0,0,25))
		end
		end
		if v:GetNWFloat("ZPos") >= 250 and v:GetNWBool("GoingToTake2") then
		v.fakebody:Remove()
		v.fakebody = nil
		v:Remove()
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.fakebody and v.fakebody != nil and v.fakebody:IsValid() then
		v.fakebody:Remove()
		v.fakebody = nil
		end
		end
		if v:GetNWBool("IsGunStealer") then
		if !v.SpawnedGunSteal then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.trash = ents.Create("prop_dynamic")
			v.trash:SetModel("models/props_junk/TrashBin01a.mdl")
			v.trash:SetPos(v:GetPos()+v:GetAngles():Up()*30+v:GetAngles():Forward()*-10)
			v.trash:SetAngles(v:GetAngles()+Angle(0,180,0))
			v.trash:Spawn()
			v.trash:SetParent(v)
			v.trash.Cannotbepicked = true
			v.zmiName = "Gun Stealer Zombie"
			v.zmiTopDesc = "Steals weapons and then runs away."
			v.zmiSpecial = "Takes enemies' active weapon"
			v.zmiDesc = "They forced me to do this. I didn't want to lose them. They were so angry."
			v.gun = nil
			v.SpawnedGunSteal = true
		end
		if noai == 0 and v:GetNPCState() != NPC_STATE_DEAD then
		if v.gun == nil then
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		if v:GetPos():Distance(v:GetEnemy():GetPos()) <= 150 then
		if v:GetEnemy():GetActiveWeapon() and v:GetEnemy():GetActiveWeapon():IsValid() then
		v.gun = v:GetEnemy():GetActiveWeapon():GetClass()
		if v:GetEnemy():GetActiveWeapon():IsScripted() and v:GetEnemy():IsPlayer() then
		v:GetEnemy():ConCommand("lastinv")
		v:GetEnemy():GetActiveWeapon():Holster()
		end
		v:GetEnemy():GetActiveWeapon():Remove()
		end
		end
		end
		else
		if !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) and !v:IsCurrentSchedule(SCHED_MOVE_AWAY_FROM_ENEMY) then
		v:SetSchedule(SCHED_MOVE_AWAY_FROM_ENEMY)
		end
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and !v.DED then
		v.DED = true
		v.trash:Remove()
		v.trash = nil
		if v.gun != nil then
		local drop = ents.Create(v.gun)
		drop:SetPos(v:GetPos()+Vector(0,0,30))
		drop:SetAngles(v:GetAngles())
		drop:Spawn()
		drop:GetPhysicsObject():SetVelocity(Vector(0,0,190))
		v.gun = nil
		end
		end
		v:SetSaveValue("m_bHeadShot",true)
		end		

		if v:GetNWBool("IsHeadCannon") then
		if !v.SpawnedHeadCannon then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.cannon = ents.Create("prop_physics")
			v.cannon:SetModel("models/props_c17/oildrum001.mdl")
			v.cannon:SetParent(v)
			v.cannon:Activate()
			v.cannon.Cannotbepicked = true
			v.cannon:Fire("setparentattachment","head")
			v.cannon:SetModelScale(.6)
			v.cannon:SetMaterial("metal2")
			v.cannon:SetColor(Color(125, 125, 125, 255)) --To fit with the original machine
			v.AttackTime = CurTime()+2
			v.zmiName = "Head Cannon Zombie"
			v.zmiTopDesc = "His mechanical gunpower powered cannon allows him to attack his enemies from long range."
			v.zmiSpecial = "Attacks from long range"
			v.zmiDesc = "Brian was an happy guy. He had plant mutation. He shooted peas at his enemy plants. He was saved. His life is boring now. But not yet..."
			v.gun = nil
			v.SpawnedHeadCannon = true
		end
		if v.cannon and v.cannon:IsValid() then
		v.cannon:SetLocalAngles(Angle(90,0,0))
		v.cannon:SetLocalPos(Vector(-10,0,0))
		end
		if noai == 0 and v:GetNPCState() != NPC_STATE_DEAD and !v:GetNWBool("PVZFrozen") and !v:GetNWBool("PVZStunned") then
		if v.AttackTime and v.AttackTime <= CurTime() then
		v.AttackTime = CurTime() + 2
		v:EmitSound("weapons/grenade_launcher1.wav")
		local proj = ents.Create("md_zex_headcannon_proj")
		proj:SetPos(v:GetPos() + v:GetAngles():Up() * 59 + v:GetAngles():Forward() * 10)
		proj:SetAngles(v:GetAngles())
		proj:SetOwner(v)
		proj:SetPhysicsAttacker(v)
		proj:Spawn()
		proj:GetPhysicsObject():SetVelocity(proj:GetAngles():Forward()*1000)
		end
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.cannon and v.cannon:IsValid() then
		ArmorGib("models/props_c17/oildrum001.mdl",.5,true,v.cannon,v,false)
		v.cannon:Remove()
		v.cannon = nil
		end
		v:SetSaveValue("m_bHeadShot",true)
		end		
		if v:GetNWBool("IsEMP") then
		if !v.SpawnedEMP then
			v.emp = ents.Create("prop_physics")
			v.emp:SetModel("models/Items/combine_rifle_ammo01.mdl")
			v.emp:SetPos(v:GetPos() + v:GetAngles():Forward() * -14 + v:GetAngles():Up() * 20)
			v.emp:SetAngles(v:GetAngles())
			v.emp:SetParent(v)
			v.emp:Spawn()
			v.emp:SetModelScale(3)
			v.emp.Cannotbepicked = true
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "EMP Zombie"
			v.zmiTopDesc = "Wears an huge EMP on the back"
			v.zmiSpecial = "His first attack will destroy the EMP, stunning enemies near it."
			v.zmiDesc = "His science project got glued on him."
			v.SpawnedEMP = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v:GetNPCState() == NPC_STATE_DEAD and v.emp and v.emp:IsValid() then
		local d = DamageInfo()
		d:SetDamage( 100 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
		v.emp:TakeDamageInfo(d)
		end
		end	
		if v:GetNWBool("IsBombHead") then
		if !v.SpawnedBomb then
			v.bomb = ents.Create("prop_physics")
			v.bomb:SetModel("models/dynamite/dynamite.mdl")
			v.bomb:SetParent(v)
			v.bomb:Activate()
			v.bomb.Cannotbepicked = true
			v.bomb:SetModelScale(1.7)
			v.bomb:Fire("setparentattachment","head")
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Bomb head Zombie"
			v.zmiTopDesc = "Wears explosive armaments on his head."
			v.zmiSpecial = "Doesn't attack but explodes after a while"
			v.zmiDesc = "When he woke up he found that his head was stuck in a bomb. Thing is, he doesn't know that."
			v.zmiSpeed = "Rapid"
			v.SpawnedBomb = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		v:SetPlaybackRate(4)
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetSchedule(SCHED_CHASE_ENEMY)
		end
		if noai == 0 then
		if !v.GotActive then
		v.GotActive = true
		v:EmitSound("ambient/fire/ignite.wav")
		timer.Simple(5,function()
		if v and v:IsValid() and v:GetNPCState() != NPC_STATE_DEAD then
		v.Exploded = true
		local d = DamageInfo()
		d:SetDamage( 50 )
		if v and v:IsValid() then
		d:SetAttacker( v.bomb )
		d:SetInflictor( v.bomb )
		end
		d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
		util.BlastDamageInfo(d,v:GetPos(),200)
		local efdata = EffectData()
		efdata:SetOrigin(v:GetPos())
		util.Effect( "Explosion", efdata )
		end
		end)
		end

		if v:IsOnGround() then
		v:SetVelocity(v:GetAngles():Forward()*190)
		else
		v:SetVelocity(v:GetAngles():Forward()*5)
		end
		end
		if v.bomb and v.bomb:IsValid() then
			bpos, bang = v:GetBonePosition(v:LookupBone("ValveBiped.HC_Body_Bone"))
			v.bomb:SetPos(bpos + v:GetAngles():Forward() * 1 + v:GetAngles():Up() * -8 + v:GetAngles():Right() * 3)
			v.bomb:SetAngles(bang + Angle(0,90,-90))
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.bomb and v.bomb:IsValid() then
		if !v.Exploded then
		BombGib(v.bomb:GetModel(),v.bomb:GetModelScale(),v.bomb,v,50,200)
		end
		v.bomb:Remove()
		v.bomb = nil
		end
		end	

		if v:GetNWBool("IsPolice") then
		if !v.SpawnedPolice then
			v.mask = ents.Create("prop_physics")
			v.mask:SetModel("models/nova/w_headgear.mdl")
			v.mask:SetParent(v)
			v.mask:Activate()
			v.mask.Cannotbepicked = true
			v.mask:SetModelScale(1.3)
			v.mask:Fire("setparentattachment","head")
			v.stunstick = ents.Create("prop_physics")
			v.stunstick:SetModel("models/weapons/w_stunbaton.mdl")
			v.stunstick:SetParent(v)
			v.stunstick:Activate()
			v.stunstick.Cannotbepicked = true
			v.stunstick:Fire("setparentattachment","Blood_Left")
			v.Armor = 175
			v.OrigArmor = 175
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Police Zombie"
			v.zmiTopDesc = "Protected from his mask, uses his stunstick to stun enemies."
			v.zmiSpecial = "His attacks stun enemies"
			v.zmiDesc = "The costume shop didn't have spoderman."
			v.zmiToughness = "Tough"
			v.SpawnedPolice = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.mask and v.mask:IsValid() then
		v.mask:SetLocalAngles(Angle(0,-90,90))
		v.mask:SetLocalPos(Vector(-3,-3,-2))
		end
		if v.stunstick and v.stunstick:IsValid() then
		v.stunstick:SetLocalAngles(Angle(0,-90,90))
		v.stunstick:SetLocalPos(Vector(2,0,1))
		end
		if v:GetNPCState() == NPC_STATE_DEAD then
		if v.mask and v.mask:IsValid() then
		v.mask:Remove()
		v.mask = nil
		end
		if v.stunstick and v.stunstick:IsValid() then
		v.stunstick:Remove()
		v.stunstick = nil
		end
		end
		end	

		if v:GetNWBool("IsBrick") then
		if !v.SpawnedBrick then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.Armor = 750
			v.OrigArmor = 750
			v.zmiName = "Brick Zombie"
			v.zmiTopDesc = "Is more resistant and slower, but creates walls to protect other zombies."
			v.zmiSpecial = "Creates walls"
			v.zmiDesc = "Looks like Lump got an enemy."
			v.zmiToughness = "Supreme"
			v.zmiSpeed = "Blocked"
			v.AttackTimer = CurTime() + 2
			v.SpawnedBrick = true
		end
		v:SetMaterial("brick/brick_model")
		v:SetSaveValue("m_bHeadShot",true)
		v:SetPlaybackRate(0.7)
		if v:GetSequenceActivity(v:GetSequence()) == ACT_WALK then
		v:SetVelocity(v:GetAngles():Forward()*-3)
		end
		if noai == 0 then
		if v:GetNPCState() != NPC_STATE_DEAD then
		if v.AttackTimer and v.AttackTimer <= CurTime() then
		v.AttackTimer = CurTime() + 4
		local wall = ents.Create("md_zex_wall")
		wall:SetPos(v:GetPos()+v:GetAngles():Forward()*25+v:GetAngles():Up()*60)
		wall:SetAngles(v:GetAngles()+Angle(90,0,0))
		wall:Spawn()
		end
		end
		end
		end

		if v:GetNWBool("IsXRay") then
		if !v.SpawnedXRay then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "X-Ray Zombie"
			v.zmiTopDesc = "X-Ray Zombies go to laser mode and viceversa after a while."
			v.zmiSpecial = "While in laser mode: goes faster, but doesn't collide, cannot be hurt and can't do damage."
			v.zmiDesc = "He doesn't need to go to the doctor, he's the problem."
			v.zmiSpeed = "Normal then Rapid"
			v.ModeTimer = CurTime() + 2
			v.SpawnedXRay = true
		end
		if v:GetNWBool("IsInLaserMode") then
		v:SetCollisionGroup(COLLISION_GROUP_VEHICLE_CLIP)
		v:SetMaterial("models/wireframe")
		v:SetColor(Color(135,255,255,255))
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		v:SetPlaybackRate(1)
		v:SetSchedule(SCHED_CHASE_ENEMY)
		else
		v:SetPlaybackRate(3)
		if v:GetEnemy() then
			if v:IsOnGround() then
				v:SetVelocity(v:GetAngles():Forward() * 150)
			end
		end
		end
		else
		v:SetMaterial(nil)
		v:SetColor(Color(255,255,255,255))
		end
		if noai == 0 then
		if v:GetNPCState() != NPC_STATE_DEAD then
		if v.ModeTimer and v.ModeTimer <= CurTime() then
		v.ModeTimer = nil
		v:SetNWBool("IsInLaserMode",true)
		timer.Simple(3,function()
		if v and v:IsValid() then
		v:SetNWBool("IsInLaserMode",false)
		v.ModeTimer = CurTime() + 9
		end
		end)
		end
		end
		end
		end

		if v:GetNWBool("IsLilPot") then
		if !v.SpawnedPot then
			v:SetNWBool("IsLil",true)
			v.pot = ents.Create("prop_physics")
			v.pot:SetModel("models/props_interiors/pot02a.mdl")
			v.pot:SetParent(v)
			v.pot:Activate()
			v.pot.Cannotbepicked = true
			v.pot:Fire("setparentattachment","head")
			v.pot:SetModelScale(1.1)
			v.Armor = 25
			v.OrigArmor = 25
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Lil' Pot Zombie"
			v.zmiTopDesc = "Runs faster wearing a pot on his head giving him some what protection."
			v.zmiSpecial = nil
			v.zmiDesc = "His head got stuck in a pot. With boiled water."
			v.zmiToughness = "Normal"
			v.SpawnedPot = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.pot and v.pot:IsValid() then
			v.pot:SetLocalAngles(Angle(0,0,150))
			v.pot:SetLocalPos(Vector(-1,4,-4))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.pot and v.pot:IsValid()) then
		v:SetNWBool("IsLilPot",false)
		ArmorGib("models/props_interiors/pot02a.mdl",1,true,v.pot,v,false)
		v.pot:Remove()
		v.pot = nil
		end
		end	

		if v:GetNWBool("IsLilCan") then
		if !v.SpawnedCan then
			v:SetNWBool("IsLil",true)
			v.can = ents.Create("prop_physics")
			v.can:SetModel("models/props_junk/garbage_metalcan002a.mdl")
			v.can:SetParent(v)
			v.can:Activate()
			v.can.Cannotbepicked = true
			v.can:Fire("setparentattachment","head")
			v.can:SetModelScale(1.7)
			v.Armor = 55
			v.OrigArmor = 55
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Lil' Can Zombie"
			v.zmiTopDesc = "Runs faster wearing a can on his head giving him some bits of protection."
			v.zmiSpecial = nil
			v.zmiDesc = "He loves beans, but not Zomb. Bean."
			v.zmiToughness = "Tough"
			v.SpawnedCan = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.can and v.can:IsValid() then
			v.can:SetLocalAngles(Angle(0,0,150))
			v.can:SetLocalPos(Vector(-1,-.5,1))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.can and v.can:IsValid()) then
		v:SetNWBool("IsLilCan",false)
		ArmorGib("models/props_junk/garbage_metalcan002a.mdl",1.7,true,v.can,v,false)
		v.can:Remove()
		v.can = nil
		end
		end	

		if v:GetNWBool("IsPaper") then
		if !v.SpawnedPaper then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Paper Zombie"
			v.zmiTopDesc = "Deals bleeding with his sharp edges."
			v.zmiSpecial = nil
			v.zmiDesc = "The printer has a problem. It made a living zombie by printing a chocolate cake with strawberry toppings."
			v.zmiToughness = "Tough"
			v.SpawnedPaper = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		end	

		if v:GetNWBool("IsReproduction") then
		if !v.SpawnedReproduction then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Respawn Zombie"
			v.zmiTopDesc = "Spawns a zombie on death."
			v.zmiSpecial = nil
			v.zmiDesc = "Someone had problems with a name that wasn't game-ish."
			local rand = math.random(1,17)
			if rand == 1 then
			v.mat = "znrm"
			elseif rand == 2 then
			v.mat = "zcrate"
			elseif rand == 3 then
			v.mat = "zacid"
			elseif rand == 4 then
			v.mat = "zfat"
			elseif rand == 5 then
			v.mat = "zflamenco"
			elseif rand == 6 then
			v.mat = "zghost"
			elseif rand == 7 then
			v.mat = "zlil"
			elseif rand == 8 then
			v.mat = "zlilpot"
			elseif rand == 9 then
			v.mat = "zlilcan"
			elseif rand == 10 then
			v.mat = "zlilhorse"
			elseif rand == 11 then
			v.mat = "zpogo"
			elseif rand == 12 then
			v.mat = "ztwirl"
			elseif rand == 13 then
			v.mat = "zbox"
			elseif rand == 14 then
			v.mat = "zholo"
			elseif rand == 15 then
			v.mat = "zemp"
			elseif rand == 16 then
			v.mat = "zheal"
			elseif rand == 17 then
			v.mat = "zreflect"
			end
			v.SpawnedReproduction = true
		end
		if v:GetNPCState() == NPC_STATE_DEAD and !v.DED then
		v.DED = true
		local newzombie = ents.Create("npc_zombie")
		newzombie:SetPos(v:GetPos())
		newzombie:SetAngles(v:GetAngles())
		newzombie:SetMaterial(v.mat)
		newzombie:Spawn()
		timer.Simple(0.1,function()
		if newzombie and newzombie:IsValid() then
		ZEXDoStun(newzombie,1.5)
		end
		end)
		local ed = EffectData()
		ed:SetOrigin( newzombie:GetPos() )
		ed:SetEntity( newzombie )
		util.Effect( "md_zex_portalspawn2", ed, true, true )
		end
		v:SetSaveValue("m_bHeadShot",true)
		end	

		if v:GetNWBool("IsRainbow") then
		if !v.SpawnedRainbow then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.radio = ents.Create("prop_physics")
			v.radio:SetModel("models/props_lab/citizenradio.mdl")
			v.radio:SetParent(v)
			v.radio:Activate()
			v.radio.Cannotbepicked = true
			v.radio:Fire("setparentattachment","head")
			v.Armor = 160
			v.OrigArmor = 160
			v.zmiName = "Rainbow Zombie"
			v.zmiTopDesc = "Wears portable music equipment to get more armor."
			v.zmiSpecial = "Zombies behind him are invincible"
			v.zmiDesc = "With every proof that he's crazy, he's just using his rainbow magic, which it's a crazy thing."
			v.zmiToughness = "Resistant"
			v.SpawnedRainbow = true
		end
		for num,zomb in pairs(ents.FindInSphere(v:GetPos()+v:GetAngles():Forward()*-250,230)) do
		ZEXAddInvinciblity(zomb,.3)
		end
		v:SetSaveValue("m_bHeadShot",true)
		if v.radio and v.radio:IsValid() then
		v.radio:SetLocalPos(Vector(0,0,-5))
		end
		if v:GetNPCState() == NPC_STATE_DEAD and v.radio and v.radio:IsValid() then
		ArmorGib("models/props_lab/citizenradio.mdl",1,true,v.radio,v,false)
		v.radio:Remove()
		v.radio = nil
		end
		v:SetSaveValue("m_bHeadShot",true)
		end	
		
		if v:GetNWBool("IsTest") then
		if !v.SpawnedRainbow then
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.zmiName = "Rainbow Zombie"
			v.zmiTopDesc = "Makes zombies behind him invincible."
			v.zmiSpecial = nil
			v.zmiDesc = "With every proof that he's crazy, he's just using his rainbow magic."
			v.SpawnedRainbow = true
		end
		for num,zomb in pairs(ents.FindInSphere(v:GetPos()+v:GetAngles():Forward()*-250,230)) do
		ZEXAddInvinciblity(zomb,.3)
		end
		v:SetSaveValue("m_bHeadShot",true)
		end	
end
end

for k,v in pairs(ents.FindByClass("npc_zombie_torso")) do
if SERVER then
	if v.IsCopy then
	v:SetColor(Color(255,255,0))
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	if !v.InfoTable then
	v.InfoTable = {}
	end
	if v.ZEX then
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	if v:GetMaterial() == "zcrawl" then
		v:SetNWBool("IsCrawl",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsCrawl")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	end
		if v:GetNWBool("IsCrawl") then
		if !v.SpawnedCrawl then
			timer.Simple(.1,function()
			v:SetModel("models/zombie/fast_torso.mdl")
			end)
			v:SetBodygroup(1,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v.body = ents.Create("prop_dynamic")
			v.body:SetModel("models/Zombie/Classic.mdl")
			v.body:SetParent(v)
			v.body:AddEffects(EF_BONEMERGE)
			v:SetNWBool("Climbing",false)
			--v.body:Spawn()
			v.zmiName = "Crawl Zombie"
			v.zmiTopDesc = "Crawls on ground and on walls"
			v.zmiSpecial = "Can climb walls."
			v.zmiDesc = "He understood how to climb walls, mountains and everything! But he doesn't know how to get down... seriously...?"
			v.SpawnedCrawl = true
		end
		v:SetSaveValue("m_bHeadShot",true)
		v:SetColor(Color(255,255,255,0))
		v:SetRenderMode( RENDERMODE_TRANSALPHA )
		v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER)
		v:SetPlaybackRate(.8)
		if v:GetNPCState() == NPC_STATE_DEAD and v.body and v.body:IsValid() then
		v.body:Remove()
		v.body = nil
		end
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		if v:GetPos().z+10 < v:GetEnemy():GetPos().z then
		local tracedata = {}
		tracedata.start = v:GetPos()
		tracedata.endpos = v:GetPos()+(v:GetAngles():Forward()*50)
		tracedata.filter = v
		local trace = util.TraceLine(tracedata)
		if trace.Hit then
		v:SetNWBool("Climbing",true)
		else
		v:SetNWBool("Climbing",false)
		end
		else
		v:SetNWBool("Climbing",false)
		end
		end
		if v:GetNWBool("Climbing") then
		v:SetVelocity(Vector(0,0,12))
		end
		if !v:GetNWBool("Climbing") and !v:IsOnGround() then
		v:SetVelocity(v:GetAngles():Forward()*1)
		end
		end
end
end


for k,v in pairs(ents.FindByClass("npc_poisonzombie")) do
if SERVER then
	if v.IsCopy then
	v:SetColor(Color(255,255,0))
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER)
	end
	if !v.InfoTable then
	v.InfoTable = {}
	end
	if v.ZEX then
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	if v:GetMaterial() == "zking" then
		v:SetNWBool("IsKing",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsKing")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zsummoner" then
		v:SetNWBool("IsSummoner",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsSummoner")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zcopier" then
		v:SetNWBool("IsCopier",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsCopier")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zgiant" then
		v:SetNWBool("IsGiant",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsGiant")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "ztough" then
		v:SetNWBool("IsTough",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsTough")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "ztoughcrate" then
		v:SetNWBool("IsToughCrate",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsToughCrate")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "ztoughstatue" then
		v:SetNWBool("IsToughStatue",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsToughStatue")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "test" then
		v:SetNWBool("IsTest",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsTest")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	end

	if v:GetNWBool("IsKing") then
		if !v.SpawnedKing then
			v.trone = ents.Create("prop_physics")
			v.trone:SetModel("models/props_interiors/Furniture_Couch02a.mdl")
			v.trone:SetParent(v)
			v.trone:Activate()
			v.trone:SetHealth(99999999999999999999999999999999999999999999999999999999999)
			v.trone:SetPos(v:GetPos() + v:GetAngles():Up() * 30)
			v.trone:SetAngles(Angle(60,v:GetAngles().y,v:GetAngles().z))
			v.trone.Cannotbepicked = true
			--v:SetHealth(200)
			v:SetBodygroup(0,0)
			v:SetBodygroup(1,0)
			v:SetBodygroup(2,0)
			v:SetBodygroup(3,0)
			v:SetBodygroup(4,0)
			v:SetBodygroup(5,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetSaveValue("m_nCrabCount",0)
			v.zmiName = "King Zombie"
			v.zmiTopDesc = "Transforms zombies into bucket zombies once."
			v.zmiSpecial = "Gives nearby zombies a bucket"
			v.zmiDesc = "Gets 100,000 brains per year. THAT'S TOO MANY CALORIES."
			v.zmiToughness = "Tough"
			v.zmiSpeed = "Brick-like"
			v.SpawnedKing = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetNPCState(NPC_STATE_INVALID)
		v:SetAngles(Angle(-60,v:GetAngles().y,v:GetAngles().z))
		for num,z in pairs(ents.FindInSphere(v:GetPos(),90)) do
		if z:GetClass() == "npc_zombie" and !z.HadBucket and z:GetMaterial() != "zlil" and !z:GetNWBool("IsRobber") and !z:GetNWBool("IsGunStealer") and !z:GetNWBool("IsHeadCannon") and !z:GetNWBool("IsDancer") and !z:GetNWBool("IsHeal") and !z:GetNWBool("IsStone") and !z:GetNWBool("IsGrave") and !z:GetNWBool("IsComputer") and !z:GetNWBool("IsBox") and !z:GetNWBool("IsFoodFight") and !z:GetNWBool("IsSkull") and !z:GetNWBool("IsLil") and !z:GetNWBool("IsLilPogo") and !z:GetNWBool("IsPostman") and !z:GetNWBool("IsReflect") and !z:GetNWBool("IsCar") and !z:GetNWBool("IsDigger") and !z:GetNWBool("IsPlasmaShield") and !z:GetNWBool("IsRocket") and !z:GetNWBool("IsInvis") and !z:GetNWBool("IsDisco") and !z:GetNWBool("IsMutated") and !z:GetNWBool("IsElectric") and !z:GetNWBool("IsHologram") and !z:GetNWBool("IsFat") then
		z:SetMaterial("zbucket")
		z:SetNWBool("IsBucket",true)
		v:EmitSound("weapons/airboat/airboat_gun_energy1.wav")
		end
		end
		end

		if v:GetNWBool("IsCopier") then
		if !v.SpawnedCopier then
			v:SetBodygroup(0,0)
			v:SetBodygroup(1,0)
			v:SetBodygroup(2,0)
			v:SetBodygroup(3,0)
			v:SetBodygroup(4,0)
			v:SetBodygroup(5,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetSaveValue("m_nCrabCount",0)
			v.CopyTime = CurTime() + 3
			v.zmiName = "Copier Zombie"
			v.zmiTopDesc = "Clones zombies."
			v.zmiSpecial = "His copies have 1 hp."
			v.zmiDesc = "Does a better job than the printer."
			v.zmiToughness = "Tough"
			v.SpawnedCopier = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
		for num,z in pairs(ents.FindInSphere(v:GetPos(),300)) do
		if z:GetClass() == "npc_zombie" or z:GetClass() == "npc_zombie_torso" or z:GetClass() == "npc_fastzombie" or z:GetClass() == "npc_poisonzombie" and z:EntIndex() != v:EntIndex() then
		if !z:GetNWBool("IsCar") and !z:GetNWBool("IsSummoner") and !z:GetNWBool("IsRocket") and !z:GetNWBool("IsPostman") and !z:GetNWBool("IsCopier") then 
		if z:GetNPCState() != NPC_STATE_DEAD and v:GetNPCState() != NPC_STATE_DEAD and z.ZEX then
		if noai == 0 and v.CopyTime and v.CopyTime <= CurTime() then
		v.CopyTime = CurTime() + 5
		local copy = ents.Create(z:GetClass())
		copy:SetPos(z:GetPos())
		copy:SetAngles(z:GetAngles())
		for count,bool in pairs(z.InfoTable) do
		copy:SetNWBool(bool,true)
		end
		copy:SetColor(Color(255,255,0))
		timer.Simple(.3,function()
		if copy and copy:IsValid() then
		copy:SetHealth(1)
		end
		end)
		copy.IsCopy = true
		copy:Spawn()
		copy:EmitSound("physics/body/body_medium_break2.wav")
		timer.Simple(.1,function()
		if copy and copy:IsValid() then
		for n,child in pairs(copy:GetChildren()) do
		if child and child:IsValid() then
		child:SetColor(Color(255,255,0,255))
		end
		end
		end
		end)
		if copy and copy:IsValid() then
		if copy:IsOnGround() then
		copy:SetVelocity(copy:GetAngles():Right()*-2000)
		else
		copy:SetVelocity(copy:GetAngles():Right()*-200)
		end
		if z:IsOnGround() then
		z:SetVelocity(z:GetAngles():Right()*2000)
		else
		z:SetVelocity(z:GetAngles():Right()*200)
		end
		end
		end
		end
		end
		end
		end
		end

		if v:GetNWBool("IsGiant") then
		if !v.SpawnedGiant then
			v:SetBodygroup(0,0)
			v:SetBodygroup(1,0)
			v:SetBodygroup(2,0)
			v:SetBodygroup(3,0)
			v:SetBodygroup(4,0)
			v:SetBodygroup(5,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetSaveValue("m_nCrabCount",0)
			v:SetModelScale(3)
			v:SetHealth(700)
			v.CopyTime = CurTime() + 3
			v.zmiName = "Giant Zombie"
			v.zmiTopDesc = "Giants zombies deal massive damage"
			v.zmiSpecial = "Throws a lil' zombie when damaged"
			v.zmiDesc = "His big body doesn't make him that hard. Infact he was killed a ton of times."
			v.zmiToughness = "Armored"
			v.SpawnedGiant = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
			v:SetBodygroup(0,0)
			v:SetBodygroup(1,0)
			v:SetBodygroup(2,0)
			v:SetBodygroup(3,0)
			v:SetBodygroup(4,0)
			v:SetBodygroup(5,0)
		for num,enemy in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if v:Disposition(enemy) == D_HT and enemy:Health() > 0 and !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) and !v:IsCurrentSchedule(SCHED_RANGE_ATTACK2) then
		v:SetSchedule(SCHED_MELEE_ATTACK1)
		end
		end
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then v:SetPlaybackRate(.5) end
		if v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) and v:GetCycle() >= .5 and v:GetCycle() <= .6 then
		for num,enemy in pairs(ents.FindInSphere(v:GetPos(),100)) do
		if v:Disposition(enemy) == D_HT and enemy:Health() > 0 then
		local d = DamageInfo()
		d:SetDamage( 200 )
		d:SetAttacker( v )
		d:SetInflictor( v )
		d:SetDamageType( DMG_SLASH )
		enemy:TakeDamageInfo(d)
		end
		end
		end
		if v:Health() <= 350 and v:GetNPCState() != NPC_STATE_DEAD and !v:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then
		if !v.Throwing and !v.ArleadyThrow then
		v.Throwing = true
		v.Throwing2 = false
		v.ArleadyThrow = true
		v:SetSchedule(SCHED_RANGE_ATTACK2)
		timer.Simple(2.1,function()
		if v:IsValid() then
		CreateZombie("npc_zombie",v:GetPos() + v:GetAngles():Forward() * 150 + v:GetAngles():Right() * 10,v:GetAngles(),v:GetAngles():Forward()*500 + v:GetAngles():Up()*500,nil,"zlil")
		end
		end)
		timer.Simple(2.3,function()
		if v:IsValid() then
		v:SetNPCState(NPC_STATE_ALERT)
		v:SetSchedule(SCHED_NONE)
		v.Throwing = false
		end
		end)
		end
		end
		end

		if v:GetNWBool("IsTough") then
		if !v.SpawnedTough then
			v:SetBodygroup(0,0)
			v:SetBodygroup(1,0)
			v:SetBodygroup(2,0)
			v:SetBodygroup(3,0)
			v:SetBodygroup(4,0)
			v:SetBodygroup(5,0)
			v:SetSaveValue("m_fIsHeadless",true)
			v:SetSaveValue("m_bHeadShot",true)
			v:SetSaveValue("m_nCrabCount",0)
			v.zmiName = "Tough Zombie"
			v.zmiTopDesc = "Is tougher than a normal zombie."
			v.zmiSpecial = nil
			v.zmiDesc = "His first second of gym made him become like this."
			v.zmiToughness = "Tough"
			v.SpawnedTough = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
		end

		if v:GetNWBool("IsToughCrate") then
		if !v.SpawnedToughMCrate then
			v:SetNWBool("IsTough",true)
			v.crate = ents.Create("prop_physics")
			v.crate:SetModel("models/props_junk/plasticcrate01a.mdl")
			v.crate:SetParent(v)
			v.crate:Activate()
			v.crate.Cannotbepicked = true
			v.crate:Fire("setparentattachment","head")
			v.crate:SetSkin(math.random(0,4))
			v.Armor = 125
			v.OrigArmor = 125
			v.zmiName = "Tough Metal Crate Zombie"
			v.zmiTopDesc = "Wears a metal crate to have more protection."
			v.zmiSpecial = nil
			v.zmiDesc = "He didn't find a shopping cart to play with."
			v.zmiToughness = "Protected"
			v.SpawnedToughMCrate = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
		if v.crate and v.crate:IsValid() then
			v.crate:SetLocalAngles(Angle(0,80,-180))
			v.crate:SetLocalPos(Vector(-11,0,7))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.crate and v.crate:IsValid()) then
		v:SetNWBool("IsToughCrate",false)
		ArmorGib("models/props_junk/plasticcrate01a.mdl",1,true,v.crate,v,false)
		v.crate:Remove()
		v.crate = nil
		end
		end

		if v:GetNWBool("IsToughStatue") then
		if !v.SpawnedToughStatue then
			v:SetNWBool("IsTough",true)
			v.statue = ents.Create("prop_physics")
			v.statue:SetModel("models/props_combine/breenbust.mdl")
			v.statue:SetParent(v)
			v.statue:Activate()
			v.statue.Cannotbepicked = true
			v.statue:Fire("setparentattachment","head")
			v.Armor = 225
			v.OrigArmor = 225
			v.zmiName = "Tough Statue-Head Zombie"
			v.zmiTopDesc = "Stucked his head in a statue, has way more protection."
			v.zmiSpecial = nil
			v.zmiDesc = "In his studio, he had a statue of a glorious man, but, his child broke it, and strangely, stucked his head in it."
			v.zmiToughness = "Powerful"
			v.SpawnedToughStatue = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
		if v.statue and v.statue:IsValid() then
			v.statue:SetLocalAngles(Angle(0,0,0))
			v.statue:SetLocalPos(Vector(-2,0,7))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.statue and v.statue:IsValid()) then
		v:SetNWBool("IsToughStatue",false)
		ArmorGib("models/props_combine/breenbust.mdl",1,true,v.statue,v,true)
		v.statue:Remove()
		v.statue = nil
		end
		end

		if v:GetNWBool("IsTest") then
		if !v.SpawnedTest then
			v:SetNWBool("IsTough",true)
			v.statue = ents.Create("prop_physics")
			v.statue:SetModel("models/props_combine/breenbust.mdl")
			v.statue:SetParent(v)
			v.statue:Activate()
			v.statue.Cannotbepicked = true
			v.statue:Fire("setparentattachment","head")
			v.Armor = 225
			v.OrigArmor = 225
			v.zmiName = "Tough Statue-Head Zombie"
			v.zmiTopDesc = "Stucked his head in a statue, has way more protection."
			v.zmiSpecial = nil
			v.zmiDesc = "In his studio, he had a statue of a glorious man, but, his child broke it, and strangely, stucked his head in it."
			v.zmiToughness = "Powerful"
			v.SpawnedTest = true
		end
		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)
		if v.statue and v.statue:IsValid() then
			v.statue:SetLocalAngles(Angle(0,0,0))
			v.statue:SetLocalPos(Vector(-2,0,7))
		end
		if v:GetNPCState() == NPC_STATE_DEAD or (v.Armor <= 0 and v.statue and v.statue:IsValid()) then
		v:SetNWBool("IsTest",false)
		ArmorGib("models/props_combine/breenbust.mdl",1,true,v.statue,v,true)
		v.statue:Remove()
		v.statue = nil
		end
		end

		if v:GetNWBool("IsSummoner") then
		if !v.SpawnedSummoner then
		v:SetModelScale(3.5)
		v:SetHealth(1000)
		v.AttackTimer = CurTime() + 1
		v.Attacking = false
		timer.Create(v:EntIndex().."Attack",7.5,0,function()
		if !v:IsValid() then timer.Remove(v:EntIndex().."Attack")
		else
		if !ents.FindByClass("npc_zombie")[10] and noai == 0 then
		v.Attacking = true
		v:SetSchedule(SCHED_RANGE_ATTACK2)
		timer.Simple(3.5,function()
		if v:IsValid() then
		v:SetSchedule(SCHED_MELEE_ATTACK1)
		v.Attacking = false
		local crate = ents.Create("prop_physics")
		crate:SetModel("models/props_junk/wood_crate002a.mdl")
		crate:SetPos(v:GetPos() + v:GetAngles():Up() * 150 + v:GetAngles():Forward() * 150 + v:GetAngles():Right() * 150)
		crate:SetAngles(v:GetAngles())
		crate:Spawn()
		v:EmitSound("weapons/slam/throw.wav",100,100,1,1)
		v:EmitSound("weapons/crossbow/bolt_fly4.wav",100,50,1,-1)
		if v:GetEnemy() and v:GetEnemy():IsValid() then
		v:PointAtEntity(v:GetEnemy())
		crate:GetPhysicsObject():SetVelocity(v:GetAngles():Up() * 2700 + (crate:GetPos() - v:GetEnemy():GetPos() ) * -50)
		else
		crate:GetPhysicsObject():SetVelocity(v:GetAngles():Up() * 200 + v:GetAngles():Forward() * 2000)
		end
		crate:SetPhysicsAttacker(v)
		crate:AddCallback("PhysicsCollide",function(ent,table)
		ent:Remove()
		local zombie1 = ents.Create("npc_zombie")
		zombie1:SetPos(ent:GetPos() + ent:GetAngles():Right() * 50)
		zombie1:SetAngles(Angle(0,0,0))
		zombie1:Spawn()
		local rnd = math.random(0,40)
		if rnd == 0 then
		zombie1:SetMaterial("znrm")
		elseif rnd == 1 then
		zombie1:SetMaterial("zlil")
		elseif rnd == 2 then
		zombie1:SetMaterial("zpot")
		elseif rnd == 3 then
		zombie1:SetMaterial("zbucket")
		elseif rnd == 4 then
		zombie1:SetMaterial("zexpbarrel")
		elseif rnd == 5 then
		zombie1:SetMaterial("zcrate")
		elseif rnd == 6 then
		zombie1:SetMaterial("zpogo")
		elseif rnd == 7 then
		zombie1:SetMaterial("zlilpogo")
		elseif rnd == 8 then
		zombie1:SetMaterial("znewspaper")
		elseif rnd == 9 then
		zombie1:SetMaterial("zballoon")
		elseif rnd == 10 then
		zombie1:SetMaterial("zcomputer")
		elseif rnd == 11 then
		zombie1:SetMaterial("zreflect")
		elseif rnd == 12 then
		zombie1:SetMaterial("zbarrier")
		elseif rnd == 13 then
		zombie1:SetMaterial("zmelonthrower")
		elseif rnd == 14 then
		zombie1:SetMaterial("zpostman")
		elseif rnd == 15 then
		zombie1:SetMaterial("zdig")
		elseif rnd == 16 then
		zombie1:SetMaterial("zplshield")
		elseif rnd == 17 then
		zombie1:SetMaterial("zrocket")
		elseif rnd == 18 then
		zombie1:SetMaterial("zhooker")
		elseif rnd == 19 then
		zombie1:SetMaterial("zinvis")
		elseif rnd == 20 then
		zombie1:SetMaterial("zdisco")
		elseif rnd == 21 then
		zombie1:SetMaterial("zbird")
		elseif rnd == 22 then
		zombie1:SetMaterial("zbox")
		elseif rnd == 23 then
		zombie1:SetMaterial("zflamenco")
		elseif rnd == 24 then
		zombie1:SetMaterial("zmutated")
		elseif rnd == 25 then
		zombie1:SetMaterial("zfoodfight")
		elseif rnd == 26 then
		zombie1:SetMaterial("zholo")
		elseif rnd == 27 then
		zombie1:SetMaterial("zfat")
		elseif rnd == 28 then
		zombie1:SetMaterial("zwb")
		elseif rnd == 29 then
		zombie1:SetMaterial("zskull")
		elseif rnd == 30 then
		zombie1:SetMaterial("zgrave")
		elseif rnd == 31 then
		zombie1:SetMaterial("zstone")
		elseif rnd == 32 then
		zombie1:SetMaterial("ztwirl")
		elseif rnd == 33 then
		zombie1:SetMaterial("zacid")
		elseif rnd == 34 then
		zombie1:SetMaterial("zbucket2")
		elseif rnd == 35 then
		zombie1:SetMaterial("zcrate2")
		elseif rnd == 36 then
		zombie1:SetMaterial("zlilhorse")
		elseif rnd == 37 then
		zombie1:SetMaterial("zdancer")
		elseif rnd == 38 then
		zombie1:SetMaterial("zheal")
		elseif rnd == 39 then
		zombie1:SetMaterial("zgunstealer")	
		elseif rnd == 40 then
		zombie1:SetMaterial("zheadcannon")
		end
		local zombie2 = ents.Create("npc_zombie")
		zombie2:SetPos(ent:GetPos() + ent:GetAngles():Right() * -50)
		zombie2:SetAngles(Angle(0,0,0))
		zombie2:Spawn()
		local rnd = math.random(0,40)
		if rnd == 0 then
		zombie2:SetMaterial("znrm")
		elseif rnd == 1 then
		zombie2:SetMaterial("zlil")
		elseif rnd == 2 then
		zombie2:SetMaterial("zpot")
		elseif rnd == 3 then
		zombie2:SetMaterial("zbucket")
		elseif rnd == 4 then
		zombie2:SetMaterial("zexpbarrel")
		elseif rnd == 5 then
		zombie2:SetMaterial("zcrate")
		elseif rnd == 6 then
		zombie2:SetMaterial("zpogo")
		elseif rnd == 7 then
		zombie2:SetMaterial("zlilpogo")
		elseif rnd == 8 then
		zombie2:SetMaterial("znewspaper")
		elseif rnd == 9 then
		zombie2:SetMaterial("zballoon")
		elseif rnd == 10 then
		zombie2:SetMaterial("zcomputer")
		elseif rnd == 11 then
		zombie2:SetMaterial("zreflect")
		elseif rnd == 12 then
		zombie2:SetMaterial("zbarrier")
		elseif rnd == 13 then
		zombie2:SetMaterial("zmelonthrower")
		elseif rnd == 14 then
		zombie2:SetMaterial("zpostman")
		elseif rnd == 15 then
		zombie2:SetMaterial("zdig")
		elseif rnd == 16 then
		zombie2:SetMaterial("zplshield")
		elseif rnd == 17 then
		zombie2:SetMaterial("zrocket")
		elseif rnd == 18 then
		zombie2:SetMaterial("zhooker")
		elseif rnd == 19 then
		zombie2:SetMaterial("zinvis")
		elseif rnd == 20 then
		zombie2:SetMaterial("zdisco")
		elseif rnd == 21 then
		zombie2:SetMaterial("zbird")
		elseif rnd == 22 then
		zombie2:SetMaterial("zbox")
		elseif rnd == 23 then
		zombie2:SetMaterial("zflamenco")
		elseif rnd == 24 then
		zombie2:SetMaterial("zmutated")
		elseif rnd == 25 then
		zombie2:SetMaterial("zfoodfight")
		elseif rnd == 26 then
		zombie2:SetMaterial("zholo")
		elseif rnd == 27 then
		zombie2:SetMaterial("zfat")
		elseif rnd == 28 then
		zombie2:SetMaterial("zwb")
		elseif rnd == 29 then
		zombie2:SetMaterial("zskull")
		elseif rnd == 30 then
		zombie2:SetMaterial("zgrave")
		elseif rnd == 31 then
		zombie2:SetMaterial("zstone")
		elseif rnd == 32 then
		zombie2:SetMaterial("ztwirl")
		elseif rnd == 33 then
		zombie2:SetMaterial("zacid")
		elseif rnd == 34 then
		zombie2:SetMaterial("zbucket2")
		elseif rnd == 35 then
		zombie2:SetMaterial("zcrate2")
		elseif rnd == 36 then
		zombie2:SetMaterial("zlilhorse")
		elseif rnd == 37 then
		zombie2:SetMaterial("zdancer")
		elseif rnd == 38 then
		zombie2:SetMaterial("zheal")
		elseif rnd == 39 then
		zombie2:SetMaterial("zgunstealer")	
		elseif rnd == 40 then
		zombie2:SetMaterial("zheadcannon")
		end
		local zombie3 = ents.Create("npc_zombie")
		zombie3:SetPos(ent:GetPos() + ent:GetAngles():Forward() * 50)
		zombie3:SetAngles(Angle(0,0,0))
		zombie3:Spawn()
		local rnd = math.random(0,40)
		if rnd == 0 then
		zombie3:SetMaterial("znrm")
		elseif rnd == 1 then
		zombie3:SetMaterial("zlil")
		elseif rnd == 2 then
		zombie3:SetMaterial("zpot")
		elseif rnd == 3 then
		zombie3:SetMaterial("zbucket")
		elseif rnd == 4 then
		zombie3:SetMaterial("zexpbarrel")
		elseif rnd == 5 then
		zombie3:SetMaterial("zcrate")
		elseif rnd == 6 then
		zombie3:SetMaterial("zpogo")
		elseif rnd == 7 then
		zombie3:SetMaterial("zlilpogo")
		elseif rnd == 8 then
		zombie3:SetMaterial("znewspaper")
		elseif rnd == 9 then
		zombie3:SetMaterial("zballoon")
		elseif rnd == 10 then
		zombie3:SetMaterial("zcomputer")
		elseif rnd == 11 then
		zombie3:SetMaterial("zreflect")
		elseif rnd == 12 then
		zombie3:SetMaterial("zbarrier")
		elseif rnd == 13 then
		zombie3:SetMaterial("zmelonthrower")
		elseif rnd == 14 then
		zombie3:SetMaterial("zpostman")
		elseif rnd == 15 then
		zombie3:SetMaterial("zdig")
		elseif rnd == 16 then
		zombie3:SetMaterial("zplshield")
		elseif rnd == 17 then
		zombie3:SetMaterial("zrocket")
		elseif rnd == 18 then
		zombie3:SetMaterial("zhooker")
		elseif rnd == 19 then
		zombie3:SetMaterial("zinvis")
		elseif rnd == 20 then
		zombie3:SetMaterial("zdisco")
		elseif rnd == 21 then
		zombie3:SetMaterial("zbird")
		elseif rnd == 22 then
		zombie3:SetMaterial("zbox")
		elseif rnd == 23 then
		zombie3:SetMaterial("zflamenco")
		elseif rnd == 24 then
		zombie3:SetMaterial("zmutated")
		elseif rnd == 25 then
		zombie3:SetMaterial("zfoodfight")
		elseif rnd == 26 then
		zombie3:SetMaterial("zholo")
		elseif rnd == 27 then
		zombie3:SetMaterial("zfat")
		elseif rnd == 28 then
		zombie3:SetMaterial("zwb")
		elseif rnd == 29 then
		zombie3:SetMaterial("zskull")
		elseif rnd == 30 then
		zombie3:SetMaterial("zgrave")
		elseif rnd == 31 then
		zombie3:SetMaterial("zstone")
		elseif rnd == 32 then
		zombie3:SetMaterial("ztwirl")
		elseif rnd == 33 then
		zombie3:SetMaterial("zacid")
		elseif rnd == 34 then
		zombie3:SetMaterial("zbucket2")
		elseif rnd == 35 then
		zombie3:SetMaterial("zcrate2")
		elseif rnd == 36 then
		zombie3:SetMaterial("zlilhorse")
		elseif rnd == 37 then
		zombie3:SetMaterial("zdancer")
		elseif rnd == 38 then
		zombie3:SetMaterial("zheal")
		elseif rnd == 39 then
		zombie3:SetMaterial("zgunstealer")	
		elseif rnd == 40 then
		zombie3:SetMaterial("zheadcannon")
		end
		local kingrand = math.random(0,100)
		if kingrand >= 75 then
		local zombie4 = ents.Create("npc_poisonzombie")
		zombie4:SetPos(ent:GetPos() + ent:GetAngles():Forward() * -50)
		zombie4:SetAngles(Angle(0,0,0))
		local randp = math.random(1,2)
		if randp == 1 then
		zombie4:SetMaterial("zcopier")
		else
		zombie4:SetMaterial("zking")
		end
		zombie4:Spawn()
		elseif kingrand >= 50 then
		local zombie4 = ents.Create("npc_fastzombie")
		zombie4:SetPos(ent:GetPos() + ent:GetAngles():Forward() * -50)
		zombie4:SetAngles(Angle(0,0,0))
		local rndf = math.random(1,2)
		if rndf == 1 then
		zombie4:SetMaterial("zdupe")
		else
		zombie4:SetMaterial("zpusher")
		end
		zombie4:Spawn()
		else
		local zombie4 = ents.Create("npc_zombie")
		zombie4:SetPos(ent:GetPos() + ent:GetAngles():Forward() * -50)
		zombie4:SetAngles(Angle(0,0,0))
		zombie4:Spawn()
		local rnd = math.random(0,40)
		if rnd == 0 then
		zombie4:SetMaterial("znrm")
		elseif rnd == 1 then
		zombie4:SetMaterial("zlil")
		elseif rnd == 2 then
		zombie4:SetMaterial("zpot")
		elseif rnd == 3 then
		zombie4:SetMaterial("zbucket")
		elseif rnd == 4 then
		zombie4:SetMaterial("zexpbarrel")
		elseif rnd == 5 then
		zombie4:SetMaterial("zcrate")
		elseif rnd == 6 then
		zombie4:SetMaterial("zpogo")
		elseif rnd == 7 then
		zombie4:SetMaterial("zlilpogo")
		elseif rnd == 8 then
		zombie4:SetMaterial("znewspaper")
		elseif rnd == 9 then
		zombie4:SetMaterial("zballoon")
		elseif rnd == 10 then
		zombie4:SetMaterial("zcomputer")
		elseif rnd == 11 then
		zombie4:SetMaterial("zreflect")
		elseif rnd == 12 then
		zombie4:SetMaterial("zbarrier")
		elseif rnd == 13 then
		zombie4:SetMaterial("zmelonthrower")
		elseif rnd == 14 then
		zombie4:SetMaterial("zpostman")
		elseif rnd == 15 then
		zombie4:SetMaterial("zdig")
		elseif rnd == 16 then
		zombie4:SetMaterial("zplshield")
		elseif rnd == 17 then
		zombie4:SetMaterial("zrocket")
		elseif rnd == 18 then
		zombie4:SetMaterial("zhooker")
		elseif rnd == 19 then
		zombie4:SetMaterial("zinvis")
		elseif rnd == 20 then
		zombie4:SetMaterial("zdisco")
		elseif rnd == 21 then
		zombie4:SetMaterial("zbird")
		elseif rnd == 22 then
		zombie4:SetMaterial("zbox")
		elseif rnd == 23 then
		zombie4:SetMaterial("zflamenco")
		elseif rnd == 24 then
		zombie4:SetMaterial("zmutated")
		elseif rnd == 25 then
		zombie4:SetMaterial("zfoodfight")
		elseif rnd == 26 then
		zombie4:SetMaterial("zholo")
		elseif rnd == 27 then
		zombie4:SetMaterial("zfat")
		elseif rnd == 28 then
		zombie4:SetMaterial("zwb")
		elseif rnd == 29 then
		zombie4:SetMaterial("zskull")
		elseif rnd == 30 then
		zombie4:SetMaterial("zgrave")
		elseif rnd == 31 then
		zombie4:SetMaterial("zstone")
		elseif rnd == 32 then
		zombie4:SetMaterial("ztwirl")
		elseif rnd == 33 then
		zombie4:SetMaterial("zacid")
		elseif rnd == 34 then
		zombie4:SetMaterial("zbucket2")
		elseif rnd == 35 then
		zombie4:SetMaterial("zcrate2")
		elseif rnd == 36 then
		zombie4:SetMaterial("zlilhorse")
		elseif rnd == 37 then
		zombie4:SetMaterial("zdancer")
		elseif rnd == 38 then
		zombie4:SetMaterial("zheal")
		elseif rnd == 39 then
		zombie4:SetMaterial("zgunstealer")	
		elseif rnd == 40 then
		zombie4:SetMaterial("zheadcannon")
		end
		end
		end)
		end
		end)
		end
		end
		end)
		v.zmiName = "Summoner Zombie"
		v.zmiTopDesc = "Creates everytype of zombie."
		v.zmiSpecial = "Throws giant crates that can spawn every type of zombie."
		v.zmiDesc = "Looks like he likes to CREATE zombies with CRATES."
		v.zmiToughness = "Supreme"
		v.zmiSpeed = "Brick-like"
		v.SpawnedSummoner = true
		end
		v:SetKeyValue("playbackrate",".6")

		v:SetBodygroup(0,0)
		v:SetBodygroup(1,0)
		v:SetBodygroup(2,0)
		v:SetBodygroup(3,0)
		v:SetBodygroup(4,0)
		v:SetBodygroup(5,0)

		v:SetSaveValue("m_nCrabCount",0)
		v:SetSaveValue("fRemoveHead",true)
		v:SetSaveValue("fRagdollBody",true)
		v:SetSaveValue("fRagdollCrab",false)
		v:SetSaveValue("m_fIsHeadless",true)
		v:SetSaveValue("m_bHeadShot",true)
		v:SetSaveValue("flDamageThreshold",100)
		v:SetSaveValue("m_bHeadShot",true)

		if !v.Attacking then
		v:SetNPCState(NPC_STATE_INVALID)
		end
		end
	end
end

for k,v in pairs(ents.FindByClass("npc_fastzombie")) do
if SERVER then
	if v.IsCopy then
	v:SetColor(Color(255,255,0))
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER)
	end
	if !v.InfoTable then
	v.InfoTable = {}
	end	
	if v.ZEX then
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	if v:GetMaterial() == "zpusher" then
		v:SetNWBool("IsPusher",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsPusher")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "zdupe" then
		v:SetNWBool("IsDupe",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsDupe")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	elseif v:GetMaterial() == "test" then
		v:SetNWBool("IsTest",true)
		v:SetMaterial(nil)
		table.insert(v.InfoTable,"IsTest")
		duplicator.StoreEntityModifier(v,"ZEXDupe",v.InfoTable)
		v.ZEX = true
	end

	if v:GetNWBool("IsPusher") then
	if !v.SpawnedPush then
	v:SetBodygroup(1,0)
	v:SetSaveValue("m_fIsHeadless",true)
	v:SetSaveValue("m_bHeadShot",true)
	v.zmiName = "Pusher Zombie"
	v.zmiTopDesc = "Pushes zombies forward."
	v.zmiSpecial = nil
	v.zmiDesc = "He is a bully. But he was bullied too."
	v.zmiSpeed = "Rapid"
	v.SpawnedPush = true
	end
	v:SetSaveValue("m_bHeadShot",true)
	if noai == 0 then
	for num,zomb in pairs(ents.FindInSphere(v:GetPos(),70)) do
	if (zomb:GetClass() == "npc_zombie" or (zomb:GetClass() == "npc_fastzombie" and zomb != v) or zomb:GetClass() == "npc_poisonzombie") and !v.Attacking then
	v.Attacking = true
	v:SetSchedule(SCHED_MELEE_ATTACK1)
	zomb:SetAngles(v:GetAngles())
	if !zomb:IsOnGround() then
	zomb:SetVelocity(v:GetAngles():Forward() * 500 + Vector(0,0,100))
	else
	zomb:SetVelocity(v:GetAngles():Forward() * 5000 + Vector(0,0,100))
	end
	--v:SetVelocity(v:GetAngles():Forward() * 5000 + Vector(0,0,500))
	timer.Simple(.5,function()
	if v:IsValid() then
	v.Attacking = false
	end
	end)
	end
	end
	end
	end

	if v:GetNWBool("IsDupe") then
	if !v.SpawnedDupe then
	v:SetBodygroup(1,0)
	v:SetSaveValue("m_fIsHeadless",true)
	v:SetSaveValue("m_bHeadShot",true)
	v:SetCollisionGroup( COLLISION_GROUP_PUSHAWAY + COLLISION_GROUP_DEBRIS_TRIGGER )
	v.zmiName = "Dupe Zombie"
	v.zmiTopDesc = "Multiplies until becoming 10."
	v.zmiSpecial = "Shares health with the clone."
	v.zmiDesc = "This zombie caused extreme crashes."
	v.DupeTime = CurTime() + 3
	v.zmiSpeed = "Rapid"
	v.SpawnedDupe = true
	end
	v:SetSaveValue("m_bHeadShot",true)
	if !ents.FindByClass("npc_fastzombie")[10] then
	if v:GetNPCState() != NPC_STATE_DEAD and noai == 0 and v.DupeTime and v.DupeTime <= CurTime() then
	v.DupeTime = CurTime() + 4
	if v:IsOnGround() then
	v:SetVelocity(v:GetAngles():Right()*1000)
	else
	v:SetVelocity(v:GetAngles():Right()*300)
	end
	CreateZombie("npc_fastzombie",v:GetPos(),v:GetAngles(),v:GetAngles():Right()*-1000,Color(0,185,255,255),"zdupe",true,v,v)
	end
	end
	end

	if v:GetNWBool("IsTest") then
	if !v.SpawnedTest then
	v:SetBodygroup(1,0)
	v:SetSaveValue("m_fIsHeadless",true)
	v:SetSaveValue("m_bHeadShot",true)
	v.zmiName = "Dupe Zombie"
	v.zmiTopDesc = "Multiplies until becoming 10."
	v.zmiSpecial = "Shares health with the clone."
	v.zmiDesc = "This zombie caused extreme crashes."
	v.zmiSpeed = "Rapid"
	v.SpawnedTest = true
	end
	v:SetSaveValue("m_bHeadShot",true)
	end
end
end
end)

hook.Add("EntityRemoved","ZEXOnRemove",function(ent)
if ent and ent:IsValid() and ent:GetClass() == "npc_zombie" and ent:GetNWBool("IsGunStealer") then
if ent.gun and ent.gun != nil then
local drop = ents.Create(ent.gun)
drop:SetPos(ent:GetPos()+Vector(0,0,30))
drop:SetAngles(ent:GetAngles())
drop:Spawn()
drop:GetPhysicsObject():SetVelocity(Vector(0,0,190))
end
end
end)

hook.Add("EntityEmitSound","ZEX_Sound",function(t)
if t.Entity and t.Entity:IsValid() and t.Entity:GetClass() == "npc_zombie" then
if t.Entity:GetNWBool("IsLil") or t.Entity:GetNWBool("IsLilPogo") or t.Entity:GetNWBool("IsLilHorse") then
t.Pitch = t.Pitch + 20
return true
end
end
end)

hook.Add("OnNPCKilled","MDMoreZombiesDeathHook",function(npc,att,inf)
if npc:GetClass() == "npc_zombie" and npc:GetNWBool("IsReflect") then
npc:EmitSound("physics/glass/glass_largesheet_break3.wav") 
npc:Remove()
end

if npc:GetClass() == "npc_fastzombie" and (npc.IsDupe) then
npc:EmitSound("physics/glass/glass_largesheet_break3.wav")
npc:Remove()
end

if inf and inf:IsValid() and inf:GetClass() == "prop_combine_ball" then return end
if npc:GetNWBool("IsPogo") then
npc:Remove()
local corpse = ents.Create("prop_ragdoll")
corpse:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
corpse:SetPos(npc:GetPos())
corpse:SetAngles(npc:GetAngles())
corpse:SetModel("models/Humans/corpse1.mdl")
corpse:Spawn()
corpse:Activate()
corpse:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
SafeRemoveEntityDelayed(corpse,9)
end

if npc:GetNWBool("IsGrave") then
npc:Remove()
local corpse = ents.Create("prop_ragdoll")
corpse:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
corpse:SetPos(npc:GetPos())
corpse:SetAngles(npc:GetAngles())
corpse:SetModel("models/player/charple.mdl")
corpse:Spawn()
corpse:Activate()
corpse:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
SafeRemoveEntityDelayed(corpse,9)
end

if npc:GetNWBool("IsMelonThrower") then
npc:Remove()
local corpse = ents.Create("prop_ragdoll")
corpse:SetPos(npc:GetPos())
corpse:SetAngles(npc:GetAngles())
corpse:SetModel("models/Zombie/Classic.mdl")
corpse:Spawn()
corpse:Activate()
corpse:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
local corpse2 = ents.Create("prop_dynamic")
corpse2:SetPos(npc:GetPos())
corpse2:SetAngles(npc:GetAngles())
corpse2:SetModel("models/player/zombie_soldier.mdl")
corpse2:SetParent(corpse)
corpse2:AddEffects(EF_BONEMERGE)
corpse2:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
SafeRemoveEntityDelayed(corpse,9)
end
end)

hook.Add("EntityTakeDamage", "ZEXZombiesPropsDMG", function(ent, dmginfo)
if ent:GetNWBool("ZEXInvincible") then return true end
if dmginfo:GetAttacker() and dmginfo:GetAttacker():GetNWBool("IsAcid") and !ent.Poisoned then
dmginfo:SetDamageType(DMG_POISON + DMG_ACID)
lastattacker = dmginfo:GetAttacker() or nil
timer.Simple(3.5,function() ent.Poisoned = false end)
ent.Poisoned = true
timer.Create("poisonapply"..ent:EntIndex(),.6,5,function()
if ent and ent:IsValid() then
local d = DamageInfo()
d:SetDamage( 10 )
if lastattacker and lastattacker:IsValid() then
d:SetAttacker( lastattacker )
d:SetInflictor( lastattacker )
else
d:SetAttacker( ent )
d:SetInflictor( ent )
end
d:SetDamageType(DMG_POISON + DMG_ACID)
ent:TakeDamageInfo(d)
end
end)
end

if dmginfo:GetAttacker() and dmginfo:GetAttacker():GetNWBool("IsPaper") then
timer.Create(ent:EntIndex().."ZEXbleeding",.2,15,function()
if ent and ent:IsValid() then
if ent:Health() <= 0 then timer.Remove(ent:EntIndex().."ZEXbleeding") end
local d = DamageInfo()
d:SetDamage(1)
d:SetAttacker(ent)
d:SetDamageType(DMG_SLASH)
ent:TakeDamageInfo(d)
end
end)
end

if ent and ent:IsValid() and ent:GetNWBool("IsInLaserMode") then
dmginfo:SetDamage(0)
end

if dmginfo:GetAttacker() and dmginfo:GetAttacker():GetNWBool("IsPolice") then
if ent and ent:IsValid() then
ZEXDoStun(ent,.7)
end
end
if dmginfo:GetAttacker() and dmginfo:GetAttacker():GetClass() == "npc_zombie" and (dmginfo:GetAttacker():GetNWBool("IsLil") or dmginfo:GetAttacker():GetNWBool("IsLilPogo") or dmginfo:GetAttacker():GetNWBool("IsLilHorse")) then
dmginfo:SetDamage(dmginfo:GetDamage()/2)
end
if ent:IsNPC() then
if ent.ZEX then

--Armor sounds	
if ent:GetNWBool("IsBucket") or ent:GetNWBool("IsBucket2") or ent:GetNWBool("IsLilPot") or ent:GetNWBool("IsLilCan") or ent:GetNWBool("IsToughCrate") then
ent:EmitSound("SolidMetal.BulletImpact")
end
if ent:GetNWBool("IsPot") then
ent:EmitSound("Pottery.BulletImpact")
end
if ent:GetNWBool("IsComputer") then
ent:EmitSound("Computer.BulletImpact")
end
if ent:GetNWBool("IsSkull") or ent:GetNWBool("IsToughStatue") then
ent:EmitSound("Concrete.ImpactHard")
end
if ent:GetNWBool("IsFoodFight") then
ent:EmitSound("Watermelon.BulletImpact")
end
if ent:GetNWBool("IsBox") then
ent:EmitSound("Cardboard.BulletImpact")
end

--Ragdoll fix
if ent:GetNWBool("IsMelonThrower") then
dmginfo:SetDamageType(dmginfo:GetDamageType() + DMG_REMOVENORAGDOLL)
else
--Anti damage boost for headshots or other shit	
if dmginfo:GetDamageType() != DMG_BURN and dmginfo:GetDamageType() != DMG_DISSOLVE then
dmginfo:SetDamageType(DMG_CLUB)
else
dmginfo:SetDamageType(dmginfo:GetDamageType())
end
end
--Armor
if ent.Armor and ent.Armor > 0 then
ent.Armor = math.Clamp(ent.Armor - dmginfo:GetDamage(),0,1000000)
if dmginfo:GetAttacker() and dmginfo:GetAttacker():IsValid() and dmginfo:GetAttacker():EntIndex() == ent:EntIndex() then return false end
if dmginfo:GetDamage() < ent.Armor + 26 then --zombies don't take damage if the armor broke at the same time. + Midair armor fix
return true
end
end

--HC remover
timer.Simple(.005,function()
for num2,npc2 in pairs(ents.GetAll()) do
if npc2:GetClass() == "npc_headcrab" or npc2:GetClass() == "npc_headcrab_fast" or npc2:GetClass() == "npc_headcrab_poison" then
npc2:Remove()
end
end
end)
end
end

--Items (pogo,newspaper, etc..)
for k,v in pairs(ents.FindByClass("npc_zombie")) do
if v:GetNWBool("IsPogo") or v:GetNWBool("IsLilPogo") then
if ent and ent:IsValid() and v.pogo:IsValid() and ent == v.pogo then 
v.pogo.hp = v.pogo.hp - dmginfo:GetDamage()
end
if v.pogo.hp and v.pogo.hp <= 0 then
v.pogo:Remove()
local pogoprop = ents.Create("prop_physics")
pogoprop:SetModel("models/props_c17/canister01a.mdl")
pogoprop:SetPos(v.pogo:GetPos())
pogoprop:SetAngles(v.pogo:GetAngles())
pogoprop:Spawn()
pogoprop.Cannotbepicked = true
pogoprop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
pogoprop:SetSaveValue("m_bFadeOut",true)
pogoprop:SetSaveValue("m_flFadeTime",CurTime() + 5)
if v:GetNWBool("IsPogo") then
v:SetMaterial("znrm")
v:SetNWBool("HasntPogo",true)
end
if v:GetNWBool("IsLilPogo") then pogoprop:SetModelScale(.6) end
timer.Simple(5,function()
pogoprop:Remove()
end)
end
end
if v:GetNWBool("IsNewspaper") then
if ent and ent:IsValid() and v.newspaper and v.newspaper:IsValid() and ent == v.newspaper then 
v.newspaper.hp = v.newspaper.hp - dmginfo:GetDamage()
end
if v.newspaper and v.newspaper.hp and v.newspaper.hp <= 0 then
v.newspaper:Remove()
v.newspaper = nil
v:SetNWBool("IsNewspaper",false)
end
end
if v:GetNWBool("IsBalloon") then
if ent and ent:IsValid() and v.balloon:IsValid() and ent == v.balloon then 
v.balloon.hp = v.balloon.hp - dmginfo:GetDamage()
end
if v.balloon.hp and v.balloon.hp <= 0 then
v.balloon:Remove()
v.ripballoon = true
v:SetAngles(Angle(0,v:GetAngles().y,v:GetAngles().z))
v:SetMaterial("znrm")
v:SetNWBool("IsBalloon",false)
end
end
if v:GetNWBool("IsBird") then
if ent and ent:IsValid() and v.bird:IsValid() and ent == v.bird then 
v.bird.hp = v.bird.hp - dmginfo:GetDamage()
end
if v.bird.hp and v.bird.hp <= 0 then
v.bird:Remove()
v.ripbird = true
v:SetAngles(Angle(0,v:GetAngles().y,v:GetAngles().z))
v:SetMaterial("znrm")
v:SetNWBool("IsBird",false)
end
end
if v:GetNWBool("IsHologram") then
if ent and ent:IsValid() and v.emitter:IsValid() and ent == v.emitter then 
v.emitter.hp = v.emitter.hp - dmginfo:GetDamage()
end
if v.emitter.hp and v.emitter.hp <= 0 and !v.dead then
v.emitter:Remove()
v.dead = true
dmginfo2 = dmginfo
dmginfo2:SetDamage(dmginfo:GetDamage()*1000)
dmginfo2:SetDamageType(DMG_DISSOLVE)
v:TakeDamageInfo(dmginfo2)
end
end
if v:GetNWBool("IsEMP") then
if ent and ent:IsValid() and v.emp and v.emp:IsValid() and ent == v.emp then 
v.emp:Remove()
v.emp = nil
v:SetNWBool("IsEMP",false)
v:EmitSound("weapons/flashbang/flashbang_explode2.wav")
for num,en in pairs(ents.FindInSphere(v:GetPos(),250)) do
if en and en:IsValid() and v:Disposition(en) == D_HT then
if en:GetPhysicsObject():IsValid() then
en:GetPhysicsObject():SetVelocity( 500 * (en:LocalToWorld(en:OBBCenter()) - v:GetPos()):GetNormalized() )
end
en:SetVelocity( 500 * (en:LocalToWorld(en:OBBCenter()) - v:GetPos()):GetNormalized() )
en:EmitSound("ambient/energy/weld1.wav",50)
ZEXDoStun(en,1)
end
end
end


end
end
end)

hook.Add("Move","MDZEXPLYSlowdowns",function(ply,mv)
if ply.Fatslow then
if ply:KeyDown(IN_FORWARD) then
mv:SetForwardSpeed( 80 )
end
if ply:KeyDown(IN_BACK) then
mv:SetForwardSpeed( -80 )
end
if ply:KeyDown(IN_MOVERIGHT) then
mv:SetSideSpeed( 80 )
end
if ply:KeyDown(IN_MOVELEFT) then
mv:SetSideSpeed( -80 )
end
end
end)


list.Set( "NPC", "md_zex_zombie", {
	Name = "Standard Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "znrm"
} )

list.Set( "NPC", "md_zex_littlezombie", {
	Name = "Lil' Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zlil"
} )

list.Set( "NPC", "md_zex_explosivebarrelzombie", {
	Name = "Explosive Barrel Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zexpbarrel"
} )

list.Set( "NPC", "md_zex_cratezombie", {
	Name = "Crate Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zcrate"
} )

list.Set( "NPC", "md_zex_potzombie", {
	Name = "Flower pot Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zpot"
} )

list.Set( "NPC", "md_zex_bucketzombie", {
	Name = "Bucket Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbucket"
} )

list.Set( "NPC", "md_zex_pogozombie", {
	Name = "Pogo Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zpogo"
} )

list.Set( "NPC", "md_zex_lilpogozombie", {
	Name = "Lil' Pogo Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zlilpogo"
} )

list.Set( "NPC", "md_zex_newspaperzombie", {
	Name = "Newspaper Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "znewspaper"
} )

list.Set( "NPC", "md_zex_balloonzombie", {
	Name = "Balloon Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zballoon"
} )

list.Set( "NPC", "md_zex_zombieking", {
	Name = "Zombie King",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zking"
} )

list.Set( "NPC", "md_zex_melonthrowerzombie", {
	Name = "Soldier Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zmelonthrower"
} )

list.Set( "NPC", "md_zex_summonerzombie", {
	Name = "Summoner Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zsummoner"
} )

list.Set( "NPC", "md_zex_pusherzombie", {
	Name = "Pusher Zombie",
	Class = "npc_fastzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zpusher"
} )

list.Set( "NPC", "md_zex_computerzombie", {
	Name = "Computer Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zcomputer"
} )

list.Set( "NPC", "md_zex_postmanzombie", {
	Name = "Post-zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zpostman"
} )

list.Set( "NPC", "md_zex_reflectzombie", {
	Name = "Reflect Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zreflect"
} )

list.Set( "NPC", "md_zex_barrierzombie", {
	Name = "Barrier Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbarrier"
} )

list.Set( "NPC", "md_zex_carzombie", {
	Name = "Car Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zcar"
} )

list.Set( "NPC", "md_zex_diggerzombie", {
	Name = "Digger Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zdig"
} )

list.Set( "NPC", "md_zex_plasmashieldzombie", {
	Name = "Plasma Shield Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zplshield"
} )

list.Set( "NPC", "md_zex_rocketzombie", {
	Name = "Rocket Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zrocket"
} )

list.Set( "NPC", "md_zex_hookzombie", {
	Name = "Hook Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zhooker"
} )

list.Set( "NPC", "md_zex_inviszombie", {
	Name = "Invisible Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zinvis"
} )

list.Set( "NPC", "md_zex_discozombie", {
	Name = "Disco Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zdisco"
} )

list.Set( "NPC", "md_zex_birdzombie", {
	Name = "Bird Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbird"
} )

list.Set( "NPC", "md_zex_boxzombie", {
	Name = "Box-head Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbox"
} )

list.Set( "NPC", "md_zex_flamencozombie", {
	Name = "Flamenco Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zflamenco"
} )

//list.Set( "NPC", "md_zex_eleczombie", {
//	Name = "Electric Zombie",
//	Class = "npc_zombie",
//	Category = "Zombies Expansion",
//	KeyValues = { SquadName = "zombies" },
//	Material = "zelectric"
//} )

list.Set( "NPC", "md_zex_dupezombie", {
	Name = "Dupe Zombie",
	Class = "npc_fastzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zdupe"
} )

list.Set( "NPC", "md_zex_copierzombie", {
	Name = "Copier Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zcopier"
} )

//list.Set( "NPC", "md_zex_dinozombie", {
//	Name = "Zombie dinosaur",
//	Class = "npc_zombie",
//	Category = "Zombies Expansion",
//	KeyValues = { SquadName = "zombies" },
//	Material = "zdino"
//} )

list.Set( "NPC", "md_zex_mutatedzombie", {
	Name = "Mutated Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zmutated"
} )

list.Set( "NPC", "md_zex_ffzombie", {
	Name = "Food Fight Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zfoodfight"
} )

list.Set( "NPC", "md_zex_holozombie", {
	Name = "Hologram Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zholo"
} )

list.Set( "NPC", "md_zex_fatzombie", {
	Name = "Fat Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zfat"
} )

list.Set( "NPC", "md_zex_wbzombie", {
	Name = "Wheel barrow Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zwb"
} )

list.Set( "NPC", "md_zex_crawlzombie", {
	Name = "Crawl Zombie",
	Class = "npc_zombie_torso",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zcrawl"
} )

list.Set( "NPC", "md_zex_skullzombie", {
	Name = "Skull Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zskull"
} )

list.Set( "NPC", "md_zex_gravezombie", {
	Name = "Grave Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zgrave"
} )

list.Set( "NPC", "md_zex_stonezombie", {
	Name = "Stone Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zstone"
} )

list.Set( "NPC", "md_zex_twirlzombie", {
	Name = "Twirl Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "ztwirl"
} )

list.Set( "NPC", "md_zex_acidzombie", {
	Name = "Acid Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zacid"
} )

list.Set( "NPC", "md_zex_bucketzombie_tier2", {
	Name = "Cooking pot Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbucket2"
} )

list.Set( "NPC", "md_zex_cratezombie_tier2", {
	Name = "Big Crate Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zcrate2"
} )

list.Set( "NPC", "md_zex_giantzombie", {
	Name = "Giant Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zgiant"
} )

list.Set( "NPC", "md_zex_lilhorsezombie", {
	Name = "Lil' Horse Rider Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zlilhorse"
} )

list.Set( "NPC", "md_zex_dancerzombie", {
	Name = "Dancer Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zdancer"
} )

list.Set( "NPC", "md_zex_healzombie", {
	Name = "Heal Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zheal"
} )

list.Set( "NPC", "md_zex_ghostzombie", {
	Name = "Ghost Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zghost"
} )

list.Set( "NPC", "md_zex_robberzombie", {
	Name = "Robber Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zrobber"
} )

list.Set( "NPC", "md_zex_gunstealerzombie", {
	Name = "Gun Stealer Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zgunstealer"
} )

list.Set( "NPC", "md_zex_headcannonzombie", {
	Name = "Headcannon Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zheadcannon"
} )

list.Set( "NPC", "md_zex_empzombie", {
	Name = "EMP Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zemp"
} )

list.Set( "NPC", "md_zex_bombheadzombie", {
	Name = "Bomb Head Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbombhead"
} )

list.Set( "NPC", "md_zex_policezombie", {
	Name = "Police Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zpolice"
} )

list.Set( "NPC", "md_zex_xrayzombie", {
	Name = "X-Ray Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zxray"
} )

list.Set( "NPC", "md_zex_brickzombie", {
	Name = "Brick Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zbrick"
} )

list.Set( "NPC", "md_zex_paperzombie", {
	Name = "Paper Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zpaper"
} )

list.Set( "NPC", "md_zex_lilpotzombie", {
	Name = "Lil' Pot Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zlilpot"
} )

list.Set( "NPC", "md_zex_lilcanzombie", {
	Name = "Lil' Can Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zlilcan"
} )

list.Set( "NPC", "md_zex_toughzombie", {
	Name = "Tough Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "ztough"
} )

list.Set( "NPC", "md_zex_toughcratezombie", {
	Name = "Tough Metal Crate Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "ztoughcrate"
} )

list.Set( "NPC", "md_zex_toughstatuezombie", {
	Name = "Tough Statue Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "ztoughstatue"
} )

list.Set( "NPC", "md_zex_reproductionzombie", {
	Name = "Respawn Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zrepro"
} )

list.Set( "NPC", "md_zex_rainbowzombie", {
	Name = "Rainbow Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "zrainbow"
} )

if ZEXTest then
list.Set( "NPC", "md_zex_testzombie", {
	Name = "ZZZZ Zombie",
	Class = "npc_zombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "test"
} )

list.Set( "NPC", "md_zex_testpzombie", {
	Name = "ZZZZ Poison Zombie",
	Class = "npc_poisonzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "test"
} )

list.Set( "NPC", "md_zex_testfzombie", {
	Name = "ZZZZ Fast Zombie",
	Class = "npc_fastzombie",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
	Material = "test"
} )
end

list.Set( "NPC", "md_zex_item_bucket", {
	Name = "\aBucket",
	Class = "prop_physics",
	Model = "models/props_junk/MetalBucket01a.mdl",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
} )

list.Set( "NPC", "md_zex_item_pot", {
	Name = "\aPot",
	Class = "prop_physics",
	Model = "models/props_junk/terracotta01.mdl",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
} )

list.Set( "NPC", "md_zex_item_barrel", {
	Name = "\aExplosive Barrel",
	Class = "prop_physics",
	Model = "models/props_c17/oildrum001_explosive.mdl",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
} )

list.Set( "NPC", "md_zex_item_newspaper", {
	Name = "\aNewspaper",
	Class = "prop_physics",
	Model = "models/props_junk/garbage_newspaper001a.mdl",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
} )

list.Set( "NPC", "md_zex_item_barrier", {
	Name = "\aBarrier",
	Class = "prop_physics",
	Model = "models/props_junk/wood_pallet001a.mdl",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" },
} )

local function ZEXDupe(ply,ent,data)
table.Merge(ent,data)
for k,v in pairs(data) do 
ent:SetNWBool(v,true)
end
end

duplicator.RegisterEntityModifier( "ZEXDupe", ZEXDupe )