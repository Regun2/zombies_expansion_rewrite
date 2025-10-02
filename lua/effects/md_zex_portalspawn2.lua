local matRefract = Material( "model_color" )
local matLight = Material( "models/spawn_effect2" )

function EFFECT:Init( data )

	-- This is how long the spawn effect
	-- takes from start to finish.

	self.Time = 2
	self.LifeTime = CurTime() + self.Time
	self.SizeMod = 0

	local ent = data:GetEntity()

	if ( !IsValid( ent ) ) then return end
	if ( !ent:GetModel() ) then return end

	self.ParentEntity = ent
	self:SetModel( ent:GetModel() )
	self:SetPos( ent:GetPos() )
	self:SetAngles( ent:GetAngles() )
	self:SetParent( ent )

	self.ParentEntity.RenderOverride = self.RenderParent
	self.ParentEntity.SpawnEffect = self


end

function EFFECT:Think()
	if ( !IsValid( self.ParentEntity ) ) then return false end

	local PPos = self.ParentEntity:GetPos()
	self:SetPos( PPos + ( EyePos() - PPos ):GetNormal() )

	if ( self.LifeTime > CurTime() ) then
		return true
	else
	self.ParentEntity.RenderOverride = nil
	self.ParentEntity.SpawnEffect = nil
	self.ParentEntity = nil
	self:Remove()
	return
	end

	self.ParentEntity.RenderOverride = nil
	self.ParentEntity.SpawnEffect = nil

	return false

end

function EFFECT:Render()
end

function EFFECT:RenderOverlay( entity )
if entity:EntIndex() != self.ParentEntity:EntIndex() then return end
if self.LifeTime >= CurTime() and self.LifeTime <= CurTime() + .4 then
self.Alpha = self.Alpha - .05
else
self.Alpha = 1
end
	-- Place the camera a tiny bit closer to the entity.
	-- It will draw a big bigger and we will skip any z buffer problems
	local EyeNormal = entity:GetPos() - EyePos()
	local Distance = EyeNormal:Length()
	EyeNormal:Normalize()

	local Pos = EyePos() + EyeNormal * Distance * 0.01

	-- Start the new 3d camera position
	cam.Start3D( Pos, EyeAngles() )
			render.MaterialOverride( matRefract )
			render.SuppressEngineLighting( true )
			if self.Alpha then
			render.SetBlend(self.Alpha)
			end
				entity:DrawModel()
			for k,v in pairs(entity:GetChildren()) do
				v:DrawModel()
			end
			render.MaterialOverride( 0 )
			render.SuppressEngineLighting( false )
			render.SetBlend(1)
	-- Set the camera back to how it was
	cam.End3D()

end

function EFFECT:RenderParent()
	--if !self.OriginalSize then
	--self.OriginalSize = self:GetModelScale()
	--end
	--local bClipping = self.SpawnEffect:StartClip( self, 1 )
	--if self.RealSize then
	if !self.size then self.size = -1 end
	--if !self.size then self.size = 0 end
	if self.size and self.OriginalSize then
	self.size = math.Clamp(self.size + .1,-1,self.OriginalSize)
	self:SetModelScale(self.size+self.SizeMod)
	for k,v in pairs(self:GetChildren()) do
	--v:SetModelScale(self.size+self.SizeMod)
	end
	end
	--end
	self:DrawModel()
	--render.PopCustomClipPlane()
	--render.EnableClipping( bClipping )

	self.SpawnEffect:RenderOverlay( self )

end