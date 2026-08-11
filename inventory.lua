local inventory = {
    weapons = {},
    currentSlot = 1,
    maxSlots = 5
}

function inventory.load()
    inventory.weapons = {
        require("weapons.semiauto"),
        require("weapons.shotgun"),
        require("weapons.flame"),
        require("weapons.laser"),
        require("weapons.rocket")
    }

    inventory.currentSlot = 1
end

function inventory.update(dt)
    for _, currentWeapon in ipairs(inventory.weapons) do
        currentWeapon.update(dt)
    end
end

function inventory.next()
    inventory.currentSlot =
        inventory.currentSlot + 1

    if inventory.currentSlot > inventory.maxSlots then
        inventory.currentSlot = 1
    end
end

function inventory.getCurrentWeapon()
    return inventory.weapons[inventory.currentSlot]
end

return inventory
