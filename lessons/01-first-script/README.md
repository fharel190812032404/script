# Lesson 1: Your first script

Goal: open Roblox Studio, find the important windows, and write a script that
changes an **Egg** part when the game starts.

## Step 1: Open the windows you need

Open your game in Roblox Studio. Click the **View** tab at the top and turn on:

- **Explorer**: a list of everything in your game (parts, scripts, folders).
- **Properties**: settings of the thing you clicked (color, size, name...).
- **Output**: where your script prints messages and shows errors. **Always keep this open.**

## Step 2: Make an Egg part

1. In the **Home** tab, click **Part**. A grey block appears.
2. In **Explorer**, it is inside **Workspace** and called `Part`.
3. Right click it > **Rename**, call it `Egg` (capital E matters!).
4. In **Properties**, set **Shape** to `Ball` and tick **Anchored** (so it does not fall).

## Step 3: Add a Script

1. In **Explorer**, find **ServerScriptService**.
2. Hover it, click the **+**, choose **Script**.
3. Rename it `Lesson1`.
4. Delete the text inside, and paste everything from [`Lesson1.lua`](Lesson1.lua).
5. Press **Play** (F5). Look at the Egg and the Output window.

You should see the egg turn gold, get bigger, and messages in Output.
Press **Stop** (Shift+F5) when done.

## What the code means

### `print`
```lua
print("Hello from my egg game!")
```
`print` writes text into the **Output** window. Use it a lot to check what your code is doing.

### Variables
```lua
local eggsStolen = 0
local playerName = "ireng"
local isNight = false
```
A variable is a **box with a name** that keeps a value.
- `local` means "make a new box".
- Numbers: `0`, `3.5`. Text (called a *string*): `"hello"`. True/false (called a *boolean*): `true`, `false`.

You can change the value later:
```lua
eggsStolen = eggsStolen + 1
```

### Finding a Part
```lua
local egg = workspace:WaitForChild("Egg")
```
`workspace` is the same as **Workspace** in Explorer.
`WaitForChild("Egg")` means "find the thing called Egg, and wait if it is not loaded yet".

### Changing properties
```lua
egg.Color = Color3.fromRGB(255, 200, 0)
egg.Size = Vector3.new(4, 5, 4)
egg.Material = Enum.Material.Neon
```
Anything you see in the **Properties** window, you can change with code using a dot: `egg.Something = value`.

- `Color3.fromRGB(red, green, blue)`: each number is 0 to 255.
- `Vector3.new(x, y, z)`: three numbers, used for size and position.
- `Enum.Material.Neon`: a fixed list of choices. Type `Enum.Material.` and Studio shows the list.

### `task.wait`
```lua
task.wait(2)
```
Pause this script for 2 seconds.

### Comments
Lines starting with `--` are **comments**. Roblox ignores them. They are notes for you.

## If something goes wrong

Read the **red text** in Output. Common ones:

| Error | Meaning | Fix |
|-------|---------|-----|
| `Infinite yield possible on 'Workspace:WaitForChild("Egg")'` | There is no part called `Egg` | Check the name and capital letters |
| `attempt to index nil` | You used something that does not exist | Check spelling of the variable |
| Nothing happens | Script is in the wrong place, or disabled | Must be a **Script** inside **ServerScriptService** |

## Exercises

Do these yourself, then show me your code (or tell me what broke).

1. **Your own color.** Change the egg to your favourite color using `Color3.fromRGB`.
2. **Count.** Make a variable `eggsInNest = 5`. Print it. Then take 1 away (`eggsInNest = eggsInNest - 1`) and print it again.
3. **Second egg.** Make another part called `Egg2` and change it with code too (different color and material).
4. **Disappear.** After 5 seconds, make the egg invisible. Hint: the property is `Transparency`, `0` = normal, `1` = invisible.
5. **Challenge.** Move the egg up by 10 studs with code. Hint: `egg.Position = egg.Position + Vector3.new(0, 10, 0)`.

When you are done, tell me and we go to **Lesson 2: functions and loops** (we make the egg spin and float).
