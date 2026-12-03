-- Lesson 1: Your first script
-- Put this in a Script inside ServerScriptService.
-- You need a Part called "Egg" inside Workspace (see README.md).

-- 1. print writes a message in the Output window
print("Hello from my egg game!")

-- 2. Variables: boxes that keep a value
local gameName = "Egg Thief"      -- text (string)
local eggsStolen = 0               -- number
local isNight = false              -- true / false (boolean)

print("Game name:", gameName)
print("Eggs stolen at start:", eggsStolen)
print("Is it night?", isNight)

-- change a variable
eggsStolen = eggsStolen + 1
print("Eggs stolen now:", eggsStolen)

-- 3. Find the Egg part in Workspace
local egg = workspace:WaitForChild("Egg")
print("Found the egg:", egg.Name)

-- 4. Wait 2 seconds so you can see the change happen
task.wait(2)

-- 5. Change the egg's properties
egg.Color = Color3.fromRGB(255, 200, 0)     -- gold
egg.Material = Enum.Material.Neon           -- glowing
egg.Size = Vector3.new(4, 5, 4)             -- a bit taller, like an egg

print("The egg is now golden!")
