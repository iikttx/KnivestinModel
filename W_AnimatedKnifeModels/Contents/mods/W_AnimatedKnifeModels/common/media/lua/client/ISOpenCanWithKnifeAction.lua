-- W_AnimatedKnifeModels - muestra el cuchillo real al abrir latas

local knifeRecipes = {
    ["OpenCannedFoodWithKnifeOrSharpStoneFlake"]          = true,
    ["OpenWaterRationCanWithKnifeOrSharpStoneFlake"]       = true,
    ["OpenUnlabeledCanWithKnifeOrSharpStoneFlake"]         = true,
    ["OpenDentedUnlabeledCanWithKnifeOrSharpStoneFlake"]   = true,
    -- recetas de machete
    ["OpenCannedFoodWithMachete"]                          = true,
    ["OpenWaterRationCanWithMachete"]                      = true,
    ["OpenUnlabeledCanWithMachete"]                        = true,
    ["OpenDentedUnlabeledCanWithMachete"]                  = true,
}

-- tipos machete conocidos (comparación por getType(), sin depender de hasTag)
local macheteTypes = {
    ["Machete"]       = true,
    ["MacheteForged"] = true,
    ["Machete_Crude"] = true,
    ["MacheteKnife"]  = true,
}

-- recetas exclusivas de machete
local macheteRecipes = {
    ["OpenCannedFoodWithMachete"]         = true,
    ["OpenWaterRationCanWithMachete"]     = true,
    ["OpenUnlabeledCanWithMachete"]       = true,
    ["OpenDentedUnlabeledCanWithMachete"] = true,
}

-- devuelve true si el ítem es el tipo de herramienta buscado para esta receta
local function isToolItem(item, isMacheteRecipe)
    if not item then return false end
    local itemType = item:getType()
    if isMacheteRecipe then
        return macheteTypes[itemType] == true
    else
        -- para recetas de cuchillo usamos hasTag con ItemTag (siempre disponible en InventoryItem)
        local ok, result = pcall(function()
            return item:hasTag(ItemTag.SHARP_KNIFE)
        end)
        return ok and result == true
    end
end

local originalStart = ISHandcraftAction.start

function ISHandcraftAction:start()
    originalStart(self)

    if not self.craftRecipe then return end
    local recipeName = self.craftRecipe:getName()
    if not knifeRecipes[recipeName] then return end

    local isMacheteRecipe = macheteRecipes[recipeName] == true

    -- busca la herramienta entre los ítems de la acción
    local knife = nil

    if self.items then
        for i = 0, self.items:size() - 1 do
            local item = self.items:get(i)
            if isToolItem(item, isMacheteRecipe) then
                knife = item
                break
            end
        end
    end

    -- fallback: busca en mano
    if not knife then
        local primary   = self.character:getPrimaryHandItem()
        local secondary = self.character:getSecondaryHandItem()
        if isToolItem(primary, isMacheteRecipe) then
            knife = primary
        elseif isToolItem(secondary, isMacheteRecipe) then
            knife = secondary
        end
    end

    if not knife then return end

    -- override del modelo visual: pone el cuchillo/machete real en mano, lata en la otra
    local canModel = self.logic and self.logic:getModelHandTwo() or nil
    self:setOverrideHandModels(knife, canModel)
    print("[KnifeMod] model override: knife=" .. knife:getType() .. " can=" .. tostring(canModel))
end

print("[KnifeMod] ISOpenCanWithKnifeAction.lua loaded OK")
