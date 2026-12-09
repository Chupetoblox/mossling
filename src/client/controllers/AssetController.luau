--!strict
-- Trae las mallas antes de que se arme cualquier modelo. Va primero en el arranque.

local MeshLibrary = require(script.Parent.Parent.view.MeshLibrary)

local AssetController = {}

AssetController.name = "AssetController"

function AssetController.init()
	MeshLibrary.preload()
end

return AssetController
