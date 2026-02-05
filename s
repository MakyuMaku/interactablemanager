--------------------------
-- InteractableManager --
--------------------------

function DecodeCFrame(CFrames)
	return CFrame.new(unpack(CFrames))
end

function SearchBasePart(Parts, Name)
	for _, Part in pairs(Parts:GetDescendants()) do
		if Part.Name == Name then
			if Part:IsA("BasePart") then
				return Part
			end
		end	
	end
	return nil
end

local Player = nil
local Players = game:GetService("Players")
local Mouse = nil
local EventManager = nil
local Library = require(game:GetService("ReplicatedStorage").Modules.Library)
local SoundCoreAPI = nil
local ClientGameData = nil

----------------------
-- InteractableData --
----------------------

local function GetRot(Z)
	return CFrame.new((CFrame.Angles(0, 0, math.rad(Z)) * CFrame.new(4, 0, 0)).Position)
end

local function LockAnimSetup(...)
	local TweenInfos = {}
	for _, instance in pairs({...}) do
		table.insert(TweenInfos, {
			PartName = instance, 
			Time = 0.4, 
			AnimTime = 0.1, 
			Repeat = 1, 
			Reverse = true
		})
	end
	return unpack(TweenInfos)
end

local function GetTables(Table)
	local Data = {}
	for i, instance in pairs(Table) do
		if type(instance) == "table" then
			instance = GetTables(instance)
		end
		Data[i] = instance
	end
	return Data
end

----------------------

local M = {
	StateInputs = {
		OpenCloseDoor = {
			Closed = {
				NextState = "Opened", 
				Cursor = "Open"
			}, 
			Opened = {
				NextState = "Closed", 
				Cursor = "Close"
			}
		}, 
		LightSwitch  = {
			Up = {
				NextState = "Down", 
				Cursor = "Pull down"
			}, 
			Down = {
				NextState = "Up", 
				Cursor = "Pull up"
			}
		},
		UpDown = {
			Up = {
				NextState = "Down", 
				Cursor = "Pull down"
			}, 
			Down = {
				NextState = "Up", 
				Cursor = "Pull up"
			}
		},
		UpRDown = {
			Up = {
				NextState = "Down", 
				Cursor = "Pull down"
			}, 
			Down = {
				NextState = "Up", 
				Cursor = "Pull up"
			}
		},  
		UpDownRotation = {
			Up = {
				NextState = "Down", 
				Cursor = "Spin"
			}, 
			Down = {
				NextState = "Up", 
				Cursor = "Spin"
			}
		}, 
		ShowHide = {
			Shown = {
				NextState = "Hidden", 
				Cursor = "Pull down"
			}, 
			Hidden = {
				NextState = "Shown", 
				Cursor = "Pull up"
			}
		}, 
		OpenCloseLockableDoor = {
			Closed = {
				NextState = "Opened", 
				Cursor = "Open"
			}, 
			Opened = {
				NextState = "Closed", 
				Cursor = "Close"
			}, 
			Locked = {
				NextState = "LockedAnimation", 
				Cursor = "Open"
			}
		}, 
		ToggleLock = {
			Locked = {
				NextState = "Closed", 
				Cursor = "Unlock"
			}, 
			Closed = {
				NextState = "Locked", 
				Cursor = "Lock"
			}
		}, 
		DoorKeyToggle = {
			Locked = {
				NextState = "Closed", 
				Cursor = "Unlock"
			}, 
			Closed = {
				NextState = "Locked", 
				Cursor = "Lock"
			}
		}, 
		RightSlidingDoor = {
			Closed = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "Opened", 
					DragCFrame = GetRot(0)
				}, {
					Cursor = "Lock", 
					NextState = "Locked", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}, 
			Opened = {
				Cursor = "", 
				Drags = {{
					Cursor = "Close", 
					NextState = "Closed", 
					DragCFrame = GetRot(180)
				}}
			}, 
			Locked = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "LockedAnimation", 
					DragCFrame = GetRot(0)
				}, {
					Cursor = "Unlock", 
					NextState = "Closed", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}
		}, 
		LeftSlidingDoor = {
			Closed = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "Opened", 
					DragCFrame = GetRot(180)
				}, {
					Cursor = "Lock", 
					NextState = "Locked", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}, 
			Opened = {
				Cursor = "", 
				Drags = {{
					Cursor = "Close", 
					NextState = "Closed", 
					DragCFrame = GetRot(0)
				}}
			}, 
			Locked = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "LockedAnimation", 
					DragCFrame = GetRot(180)
				}, {
					Cursor = "Unlock", 
					NextState = "Closed", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}
		}, 
		RightSlidingWindow = {
			Closed = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "OpenR", 
					DragCFrame = GetRot(180)
				}}
			}, 
			OpenR = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "Closed", 
					DragCFrame = GetRot(0)
				}}
			}, 
			OpenL = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "OpenLR", 
					DragCFrame = GetRot(180)
				}}
			}, 
			OpenLR = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "OpenL", 
					DragCFrame = GetRot(0)
				}}
			}
		}, 
		LeftSlidingWindow = {
			Closed = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "OpenL", 
					DragCFrame = GetRot(0)
				}}
			}, 
			OpenL = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "Closed", 
					DragCFrame = GetRot(180)
				}}
			}, 
			OpenR = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "OpenLR", 
					DragCFrame = GetRot(0)
				}}
			}, 
			OpenLR = {
				Cursor = "", 
				Drags = {{
					Cursor = "Move", 
					NextState = "OpenR", 
					DragCFrame = GetRot(180)
				}}
			}
		}, 
		RightSlidingTwoStateDoor = {
			Closed = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "Half", 
					DragCFrame = GetRot(0)
				}, {
					Cursor = "Lock", 
					NextState = "Locked", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired", 
				}}
			}, 
			Half = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "Opened", 
					DragCFrame = GetRot(0)
				}, {
					Cursor = "Close", 
					NextState = "Closed", 
					DragCFrame = GetRot(180)
				}}
			}, 
			Opened = {
				Cursor = "", 
				Drags = {{
					Cursor = "Close", 
					NextState = "Half", 
					DragCFrame = GetRot(180)
				}}
			}, 
			Locked = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "LockedAnimation", 
					DragCFrame = GetRot(0)
				}, {
					Cursor = "Unlock", 
					NextState = "Closed", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}
		}, 
		LeftSlidingTwoStateDoor = {
			Closed = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "Half", 
					DragCFrame = GetRot(180)
				}, {
					Cursor = "Lock", 
					NextState = "Locked", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}, 
			Half = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "Opened", 
					DragCFrame = GetRot(180)
				}, {
					Cursor = "Close", 
					NextState = "Closed", 
					DragCFrame = GetRot(0)
				}}
			}, 
			Opened = {
				Cursor = "", 
				Drags = {{
					Cursor = "Close", 
					NextState = "Half", 
					DragCFrame = GetRot(0)
				}}
			}, 
			Locked = {
				Cursor = "", 
				Drags = {{
					Cursor = "Open", 
					NextState = "LockedAnimation", 
					DragCFrame = GetRot(180)
				}, {
					Cursor = "Unlock", 
					NextState = "Closed", 
					DragCFrame = GetRot(270), 
					SpecialFunction = "FrontDoorKeyRequired"
				}}
			}
		}
	}, 
	DefaultSpecialFunctions = {
		DoorKeyToggle = {
			FunctionName = "DoorKeyRequired"
		}, 
		VillageWindowL = {
			FunctionName = "VillageWindowFunc"
		}, 
		VillageWindowR = {
			FunctionName = "VillageWindowFunc"
		}, 
		LeftSlidingWindow = {
			FunctionName = "VillageWindowFunc"
		}, 
		RightSlidingWindow = {
			FunctionName = "VillageWindowFunc"
		}
	}, 
	States = {
		Door = {
			Closed = {
				Hinge = "Origin", 
				Knob = "Origin", 
				Lock = "Origin"
			}, 
			Opened = {
				Hinge = "Opened", 
				Knob = "Opened", 
				Lock = "Origin"
			}, 
			Locked = {
				Hinge = "Origin", 
				Knob = "Origin", 
				Lock = "Locked"
			}, 
			LockedAnimation = {
				Hinge = "Origin", 
				Knob = "Opened", 
				Lock = "Locked"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorOpen"
				}, 
				Animation = { {
					PartName = "Knob", 
					Time = 0.3, 
					Style = "Back"
				}, {
					PartName = "Hinge", 
					Time = 0.6, 
					Style = "Back", 
					Delay = 0.1
				} }
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorClose", 
					Delay = 0.1
				}, 
				Animation = { {
					PartName = "Hinge", 
					Time = 0.4
				}, {
					PartName = "Knob", 
					Time = 0.4
				} }
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = { {
					PartName = "Lock", 
					Time = 0.4
				} }
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = { {
					PartName = "Lock", 
					Time = 0.4
				} }
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = { LockAnimSetup("Knob") }
			}
		}, 
		Test = {
			Closed = {
				Hinge = "Origin"
			}, 
			Opened = {
				Hinge = "Opened"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorOpen"
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 8, 
					Style = "Linear"
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorClose"
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 8, 
					Style = "Linear"
				}}
			}
		}, 
		PalaceBedDoor = {
			Closed = {
				Hinge = "Origin", 
				Knob = "Origin"
			}, 
			Opened = {
				Hinge = "Opened", 
				Knob = "Opened"
			}, 
			Locked = {
				Hinge = "Origin", 
				Knob = "Locked"
			}, 
			LockedAnimation = {
				Hinge = "Locked", 
				Knob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "Knob", 
					Time = 0.4
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "Knob", 
					Time = 0.4
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("Hinge", "Knob")}
			}
		}, 
		JailDoor = {
			Closed = {
				M1 = "Origin", 
				M2 = "Origin", 
				Knob = "Origin"
			}, 
			Opened = {
				M1 = "Opened", 
				M2 = "Opened"
			}, 
			Locked = {
				M1 = "Origin", 
				M2 = "Origin", 
				Knob = "Locked"
			}, 
			LockedAnimation = {
				M1 = "Locked", 
				Knob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "M1", 
					Time = 0.6, 
					Style = "Quad"
				}, {
					PartName = "M2", 
					Time = 2.55, 
					Style = "Quad", 
					Delay = 0.25
				} }
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "M1", 
					Time = 0.6, 
					Style = "Quad", 
					Delay = 2.1999999999999997
				}, {
					PartName = "M2", 
					Time = 2.8, 
					Style = "Quad"
				} }
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = { {
					PartName = "Knob", 
					Time = 0.4
				} }
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = { {
					PartName = "Knob", 
					Time = 0.4
				} }
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = { LockAnimSetup("M1", "Knob") }
			}
		}, 
		ElevatorLever = {
			Down = {
				Hinge = "Origin"
			}, 
			Up = {
				Hinge = "Up"
			}, 
			["Down->Up"] = {
				Animation = {{
					PartName = "Hinge", 
					Time = 18, 
					Style = "Linear"
				}}
			}, 
			["Up->Down"] = {
				Animation = {{
					PartName = "Hinge", 
					Time = 33, 
					Style = "Linear"
				}}
			}
		}, 
		BasicLever = {
			Up = {
				Hinge = "Origin"
			}, 
			Down = {
				Hinge = "Down"
			}, 
			["Down->Up"] = {
				Sound = {
					Name = "SwitchOff"
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 1, 
					Style = "Quad"
				}}
			}, 
			["Up->Down"] = {
				Sound = {
					Name = "SwitchOn"
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 1, 
					Style = "Quad"
				}}
			}
		}, 
		ElevatorGear = {
			Down = {
				Hinge = "Origin"
			}, 
			Up = {
				Hinge = "Up"
			}, 
			["Down->Up"] = {
				Animation = { {
					PartName = "Hinge", 
					Time = 33, 
					Style = "Cubic", 
					Direction = "InOut", 
					AngleTween = {
						From = {2880, 0, 0}, 
						To = {0, 0, 0}
					}
				} }
			}, 
			["Up->Down"] = {
				Animation = { {
					PartName = "Hinge", 
					Time = 33, 
					Style = "Cubic", 
					Direction = "InOut", 
					AngleTween = {
						From = {0, 0, 0}, 
						To = {2880, 0, 0}
					}
				} }
			}
		}, 
		RotorDock = {
			Closed = {
				Hinge = "Origin"
			}, 
			Opened = {
				Hinge = "Opened"
			}, 
			["Closed->Opened"] = {
				Animation = {{
					PartName = "Hinge", 
					Time = 6, 
					Style = "Quad"
				}}
			}, 
			["Opened->Closed"] = {
				Animation = {{
					PartName = "Hinge", 
					Time = 6, 
					Style = "Quad"
				}}
			}
		}, 
		GardenFloor = {
			Shown = {
				Floor = "Origin", 
				Floor2 = "Origin", 
				Floor3 = "Origin", 
				Railing = "Origin", 
				Lever = "Origin"
			}, 
			Hidden = {
				Floor = "Hidden", 
				Floor2 = "Hidden", 
				Floor3 = "Hidden", 
				Railing = "Hidden", 
				Lever = "Hidden"
			}, 
			["Shown->Hidden"] = {
				Sound = {
					Name = "SwitchOn"
				}, 
				Animation = {{
					PartName = "Lever", 
					Time = 1, 
					Style = "Linear", 
					SpecialFunction = "SpecialFunction"
				}, {
					PartName = "Railing", 
					Time = 2, 
					Style = "Linear"
				}, {
					PartName = "Floor", 
					Time = 11, 
					Style = "Linear"
				}, {
					PartName = "Floor2", 
					Time = 13, 
					Style = "Linear"
				}, {
					PartName = "Floor3", 
					Time = 15, 
					Style = "Linear"
				}}
			}, 
			["Hidden->Shown"] = {
				Sound = {
					Name = "SwitchOn"
				}, 
				Animation = {{
					PartName = "Lever", 
					Time = 1, 
					Style = "Linear", 
					SpecialFunction = "SpecialFunction"
				}, {
					PartName = "Railing", 
					Time = 1.8, -- 2
					Delay = 13, 
					Style = "Linear"
				}, {
					PartName = "Floor", 
					Time = 11, 
					Style = "Linear"
				}, {
					PartName = "Floor2", 
					Time = 13, 
					Style = "Linear"
				}, {
					PartName = "Floor3", 
					Time = 15, 
					Style = "Linear"
				}}
			}
		}, 
		DoubleDoor = {
			Closed = {
				LHinge = "Origin", 
				LKnob = "Origin", 
				RHinge = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				LHinge = "Opened", 
				LKnob = "Opened", 
				RHinge = "Opened", 
				RKnob = "Opened"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorOpen"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 0.1, 
					Style = "Back"
				}, {
					PartName = "RKnob", 
					Time = 0.1, 
					Style = "Back"
				}, {
					PartName = "LHinge", 
					Time = 0.7, 
					Style = "Back", 
					Delay = 0.1
				}, {
					PartName = "RHinge", 
					Time = 0.7, 
					Style = "Back", 
					Delay = 0.1
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorClose", 
					Delay = 0.3
				}, 
				Animation = {{
					PartName = "LHinge", 
					Time = 0.5
				}, {
					PartName = "RHinge", 
					Time = 0.5
				}, {
					PartName = "LKnob", 
					Time = 0.5, 
					Style = "Back"
				}, {
					PartName = "RKnob", 
					Time = 0.5, 
					Style = "Back"
				}}
			}
		}, 
		VillageStorage = {
			Closed = {
				RHinge = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				RHinge = "Opened", 
				RKnob = "Origin"
			}, 
			Locked = {
				RHinge = "Origin", 
				RKnob = "Locked"
			}, 
			LockedAnimation = {
				RHinge = "Locked", 
				RKnob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "RKnob", 
					Time = 0.4
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "RHinge", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("RHinge", "RKnob")}
			}
		}, 
		VillageDoor = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				LHinge = "Opened", 
				RHinge = "Opened", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Locked = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Locked", 
				RKnob = "Locked"
			}, 
			LockedAnimation = {
				LHinge = "Locked", 
				RHinge = "Locked", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = { {
					PartName = "LKnob", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				} }
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 0.4
				}, {
					PartName = "RHinge", 
					Time = 0.4
				}, {
					PartName = "LKnob", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				} }
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = { LockAnimSetup("LHinge", "RHinge", "LKnob", "RKnob") }
			}
		}, 
		VillageDoor2 = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				LHinge = "Opened", 
				RHinge = "Opened", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Locked = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Locked", 
				RKnob = "Locked"
			}, 
			LockedAnimation = {
				LHinge = "Locked", 
				RHinge = "Locked", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = { {
					PartName = "LKnob", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				} }
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 0.4
				}, {
					PartName = "RHinge", 
					Time = 0.4
				}, {
					PartName = "LKnob", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				} }
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = { LockAnimSetup("LHinge", "RHinge", "LKnob", "RKnob") }
			}
		}, 
		TwoStateDoor = {
			Closed = {
				M1 = "Origin", 
				M2 = "Origin", 
				Knob = "Origin"
			}, 
			Opened = {
				M1 = "Opened", 
				M2 = "Opened", 
				Knob = "Origin"
			}, 
			Half = {
				M1 = "Half", 
				M2 = "Origin", 
				Knob = "Origin"
			}, 
			Locked = {
				M1 = "Origin", 
				M2 = "Origin", 
				Knob = "Locked"
			}, 
			LockedAnimation = {
				M1 = "Origin", 
				M2 = "Origin", 
				Knob = "Origin"
			}, 
			["Closed->Half"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "M1", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Half->Opened"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "M1", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "M2", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Opened->Half"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "M1", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "M2", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Half->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = {{
					PartName = "M1", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "Knob", 
					Time = 0.4
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "Knob", 
					Time = 0.4
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("Knob")}
			}
		}, 
		Palace3FGate = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LHinge2 = "Origin", 
				RHinge2 = "Origin", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				LHinge = "Opened", 
				RHinge = "Opened", 
				LHinge2 = "Opened", 
				RHinge2 = "Opened", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Locked = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LHinge2 = "Origin", 
				RHinge2 = "Origin", 
				LKnob = "Locked", 
				RKnob = "Locked"
			}, 
			LockedAnimation = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LHinge2 = "Origin", 
				RHinge2 = "Origin", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			["Closed->Opened"] = {
				Animation = {{
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "LHinge2", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge2", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Opened->Closed"] = {
				Animation = {{
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "LHinge2", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge2", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 0.4
				}, {
					PartName = "RKnob", 
					Time = 0.4
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("LKnob", "RKnob")}
			}
		}, 
		VillageGate = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				LHinge = "Opened", 
				RHinge = "Opened", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Locked = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Locked", 
				RKnob = "Locked"
			}, 
			LockedAnimation = {
				LHinge = "Locked", 
				RHinge = "Locked", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "VillageGate"
				}, 
				Animation = {{
					PartName = "LHinge", 
					Time = 3.1, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 3.1, 
					Style = "Linear"
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "VillageGate"
				}, 
				Animation = {{
					PartName = "LHinge", 
					Time = 3.1, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 3.1, 
					Style = "Linear"
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 1.6
				}, {
					PartName = "RKnob", 
					Time = 1.6
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 1.6
				}, {
					PartName = "RKnob", 
					Time = 1.6
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("LHinge", "RHinge", "LKnob", "RKnob")}
			}
		}, 
		PalaceGate = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Opened = {
				LHinge = "Opened", 
				RHinge = "Opened", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			Locked = {
				LHinge = "Origin", 
				RHinge = "Origin", 
				LKnob = "Locked", 
				RKnob = "Locked"
			}, 
			LockedAnimation = {
				LHinge = "Locked", 
				RHinge = "Locked", 
				LKnob = "Origin", 
				RKnob = "Origin"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "VillageGate"
				}, 
				Animation = {{
					PartName = "LHinge", 
					Time = 3.1, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 3.1, 
					Style = "Linear"
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "VillageGate"
				}, 
				Animation = {{
					PartName = "LHinge", 
					Time = 3.1, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 3.1, 
					Style = "Linear"
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 1.6
				}, {
					PartName = "RKnob", 
					Time = 1.6
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "LKnob", 
					Time = 1.6
				}, {
					PartName = "RKnob", 
					Time = 1.6
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("LHinge", "RHinge", "LKnob", "RKnob")}
			}
		}, 
		VillageWindow = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin"
			}, 
			OpenL = {
				LHinge = "Moved", 
				RHinge = "Ready"
			}, 
			OpenR = {
				LHinge = "Ready", 
				RHinge = "Moved"
			}, 
			OpenLR = {
				LHinge = "Moved", 
				RHinge = "Moved"
			}, 
			["Closed->OpenL"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["Closed->OpenR"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["OpenR->OpenLR"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["OpenL->OpenLR"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["OpenLR->OpenR"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["OpenLR->OpenL"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["OpenL->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}, 
			["OpenR->Closed"] = {
				Sound = {
					Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 2.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }
			}
		}, 
		
		VillageWindow2 = {
			Closed = {
				LHinge = "Origin", 
				RHinge = "Origin"
			}, 
			OpenL = {
				LHinge = "Ready", 
				RHinge = "Ready"
			}, 
			OpenR = {
				LHinge = "Ready", 
				RHinge = "Ready"
			}, 
			OpenLR = {
				LHinge = "Ready", 
				RHinge = "Ready"
			}, 
			["Closed->OpenL"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["Closed->OpenR"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8, 
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["OpenR->OpenLR"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["OpenL->OpenLR"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["OpenLR->OpenR"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["OpenLR->OpenL"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8, 
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["OpenL->Closed"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}, 
			["OpenR->Closed"] = {
				Sound = {
				--	Name = "DoorSlide"
				}, 
				Animation = { {
					PartName = "LHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				}, {
					PartName = "RHinge", 
					Time = 1.8,
					Style = "Sine", 
					Direction = "InOut"
				} }, 
				AfterFunction = function()
					SoundCoreAPI:Play({Name = "Yelp" .. math.random(1, 3), Parent = workspace, Volume = 3})
				end
			}
		}, 

		DoubleDrawbridge = {
			Closed = {
				Hinge = "Closed", 
				LHinge = "Closed", 
				RHinge = "Closed", 
				Progress = 0
			}, 
			Opened = {
				Hinge = "Origin", 
				LHinge = "Origin", 
				RHinge = "Origin", 
				Progress = 1
			}, 
			["Closed->Opened"] = {
				Sound = {
					Multi = { {
						Name = "SwitchOn"
					}, {
						Name = "Drawbridge"
					} }
				}, 
				Progressive = {
					To = 1, 
					Time = 36.5
				}, 
				Animation = { {
					PartName = "Hinge", 
					Time = 12, 
					ExcludeProgress = true
				}, {
					PartName = "LHinge", 
					Time = 36.5, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 36.5, 
					Style = "Linear"
				} }
			}, 
			["Opened->Closed"] = {
				Sound = {
					Multi = { {
						Name = "SwitchOff"
					}, {
						Name = "Drawbridge"
					} }
				}, 
				Progressive = {
					To = 0, 
					Time = 36.5
				}, 
				Animation = { {
					PartName = "Hinge", 
					Time = 12, 
					ExcludeProgress = true
				}, {
					PartName = "LHinge", 
					Time = 36.5, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 36.5, 
					Style = "Linear"
				} }
			}
		}, 
		DoubleDrawbridgeSwitch = {
			Closed = {
				Hinge = "Closed", 
				Progress = 0
			}, 
			Opened = {
				Hinge = "Origin", 
				Progress = 1
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "SwitchOn"
				}, 
				Progressive = {
					To = 1, 
					Time = 36.5
				}, 
				Animation = { {
					PartName = "Hinge", 
					Time = 2, 
					ExcludeProgress = true
				} }
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "SwitchOn"
				}, 
				Progressive = {
					To = 0, 
					Time = 36.5
				}, 
				Animation = { {
					PartName = "Hinge", 
					Time = 2, 
					ExcludeProgress = true
				} }
			}
		}, 
		VillageMainGate = {
			Closed = {
				Hinge = "Origin", 
				LHinge = "Origin", 
				RHinge = "Origin", 
				Progress = 0
			}, 
			Opened = {
				Hinge = "Opened", 
				LHinge = "Opened", 
				RHinge = "Opened", 
				Progress = 1
			}, 
			["Closed->Opened"] = {
				Sound = {
					Multi = {{
						Name = "SwitchOn"
					}, {
						Name = "VillageMainGate"
					}}
				}, 
				Progressive = {
					To = 1, 
					Time = 12.2
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 1, 
					ExcludeProgress = true
				}, {
					PartName = "LHinge", 
					Time = 12.2, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 12.2, 
					Style = "Linear"
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Multi = {{
						Name = "SwitchOff"
					}, {
						Name = "VillageMainGate"
					}}
				}, 
				Progressive = {
					To = 0, 
					Time = 12.2
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 1, 
					ExcludeProgress = true
				}, {
					PartName = "LHinge", 
					Time = 12.2, 
					Style = "Linear"
				}, {
					PartName = "RHinge", 
					Time = 12.2, 
					Style = "Linear"
				}}
			}
		}, 
		Switch = {
			Down = {
				Hinge = "Down"
			}, 
			Up = {
				Hinge = "Origin"
			}, 
			["Down->Up"] = {
				Animation = {{
					PartName = "Hinge", 
					Time = 0.33
				}}
			}, 
			["Up->Down"] = {
				Animation = {{
					PartName = "Hinge", 
					Time = 0.33
				}}
			}
		}, 
		LockableDoor = {
			Closed = {
				Hinge = "Origin", 
				Knob = "Origin", 
				Lock = "Origin"
			}, 
			Opened = {
				Hinge = "Opened", 
				Knob = "Opened", 
				Lock = "Origin"
			}, 
			Locked = {
				Hinge = "Origin", 
				Knob = "Origin", 
				Lock = "Locked"
			}, 
			LockedAnimation = {
				Hinge = "Origin", 
				Knob = "Opened", 
				Lock = "Locked"
			}, 
			["Closed->Opened"] = {
				Sound = {
					Name = "DoorOpen"
				}, 
				Animation = {{
					PartName = "Knob", 
					Time = 0.3, 
					Style = "Back"
				}, {
					PartName = "Hinge", 
					Time = 0.6, 
					Style = "Back", 
					Delay = 0.1
				}}
			}, 
			["Opened->Closed"] = {
				Sound = {
					Name = "DoorClose", 
					Delay = 0.1
				}, 
				Animation = {{
					PartName = "Hinge", 
					Time = 0.4
				}, {
					PartName = "Knob", 
					Time = 0.4
				}}
			}, 
			["Closed->Locked"] = {
				Sound = {
					Name = "DoorLock"
				}, 
				Animation = {{
					PartName = "Lock", 
					Time = 0.4
				}}
			}, 
			["Locked->Closed"] = {
				Sound = {
					Name = "DoorUnlock"
				}, 
				Animation = {{
					PartName = "Lock", 
					Time = 0.4
				}}
			}, 
			["Locked->LockedAnimation"] = {
				Sound = {
					Name = "DoorLocked"
				}, 
				SameState = true, 
				Animation = {LockAnimSetup("Knob")}
			}
		}
	}
}

M.StateInputs.LeftSlidingWindowFree = M.StateInputs.LeftSlidingWindow
M.StateInputs.RightSlidingWindowFree = M.StateInputs.RightSlidingWindow

M.StateInputs["LeftSlidingDoor-2SidedLock"] = GetTables(M.StateInputs.LeftSlidingDoor)

M.StateInputs["LeftSlidingDoor-2SidedLock"].Closed.Drags[2].SpecialFunction = "DoorKeyRequired"
M.StateInputs["LeftSlidingDoor-2SidedLock"].Locked.Drags[2].SpecialFunction = "DoorKeyRequired"

M.StateInputs["RightSlidingDoor-2SidedLock"] = GetTables(M.StateInputs.RightSlidingDoor)

M.StateInputs["RightSlidingDoor-2SidedLock"].Closed.Drags[2].SpecialFunction = "DoorKeyRequired"
M.StateInputs["RightSlidingDoor-2SidedLock"].Locked.Drags[2].SpecialFunction = "DoorKeyRequired"

for _, States in pairs(M.States) do
	for _, State in pairs(States) do
		if State.Animation and not State.BusyTime then
			local BusyTime = 0
			if State.Animation then
				for _, AnimationData in pairs(State.Animation) do
					local TimeDelay = AnimationData.Time + (AnimationData.Delay or 0)
					if BusyTime < TimeDelay then
						BusyTime = TimeDelay
					end
				end
			end
			State.BusyTime = BusyTime
		end
	end
end

local self = {
	Folder = game:GetService("Workspace"):WaitForChild("Interactables"), 
	PlacableFolder = game:GetService("ReplicatedStorage").Models.Placables, 
	Data = {}, 
	Data2 = {}, 
	CFrameCacheId = 0, 
	CFrameCache = {}, 
	DistanceToAnimate = 96, 
	StateInputs = M.StateInputs, 
	States = M.States, 
	Ready = false, 
}

function self:RunClient()
	Player = Players.LocalPlayer
	Mouse = Player:GetMouse()
	EventManager = Library:RequireModule("EventManager")
	SoundCoreAPI = Library:RequireModule("SoundCoreAPI")
	ClientGameData = Library:RequireModule("ClientGameData")
	--[[
	game:GetService("Workspace").Placables.DescendantAdded:Connect(function()
		Library:FastSpawn(function()
			task.wait(0.1)
			for _, Str in pairs(game:GetService("Workspace").Placables:GetChildren()) do
				if Str:IsA("StringValue") and Str.Name == "Palace Door" then
					self:SetInteractableClient(Str["Palace Door"])
					local Time = 0
					self:SnapState(Str["Palace Door"], "Opened" .. "->" .. "Closed")
					Time = Time + 1
					if Time % 20 == 0 then
						task.wait()
					end			
				end
			end
			self.Ready = true
		end)
	end)
	--]]
	Library:FastSpawn(function()
		task.wait(0.1)
		for _, Interactable in pairs(self.Folder:GetChildren()) do
			if Interactable:IsA("Model") then
				self:SetInteractableClient(Interactable)
			end
		end
		local Data = EventManager:InvokeServer("Interactable", "GetData")
		self.CFrameCache = Data.CFrameCache
		for i, CFrames in pairs(self.CFrameCache) do
			self.CFrameCache[i] = DecodeCFrame(CFrames)
		end
		for i, Model in pairs(Data.Data) do
			if Model.Model:FindFirstChild("IsPlacable") then
				print(Model.Model:FindFirstChild("IsPlacable").Value)
			end
			self.Data[i].CFrames = Model.CFrames
			for x, y in pairs(Model.CFrames) do
				for _, z in pairs(y) do
					local Success = SearchBasePart(self.Data[i].Model, x)
					local Result = nil
					if Success then
						Result = Success:FindFirstChild("OriginalCFrame") and Success.OriginalCFrame.Value or Success.CFrame
					else
						warn("No RootPart", self.Data[i].Model)
					end
					z.rootCF = z.rootCF and self.CFrameCache[z.rootCF] or Result
					z.targ = self.CFrameCache[z.targ]					
				end
			end
			self.Data[i].ModelType = Model.ModelType
			self.Data[i].DistanceToAnimate = Model.DistanceToAnimate			
		end
		local Time = 0
		for _, Datas in pairs(self.Data) do
			if Datas.State == "Up" then
				
			end
			self:SnapState(Datas, Datas.State .. "->" .. Datas.State)
			Time = Time + 1
			if Time % 20 == 0 then
				-- Anti rat lag
				task.wait()
			end			
		end
		self.Ready = true
	end)
end

function self:Anchor(Model)
	for _, Part in pairs(Model.Model:GetDescendants()) do
		if Part:IsA("BasePart") and (Part:FindFirstChildWhichIsA("Weld") or Part:FindFirstChildWhichIsA("Motor6D")) then
			Part.Anchored = false
		end
	end
end

function self:DoState(Model, Animation)
	if not Model or not Model.Model then
		print("DoState no data or model", Model, Model and Model.Model or "?")
		return
	end
	if Library:PlayerIsNearAny(Players.LocalPlayer, Model.DistParts, Model.DistanceToAnimate or self.DistanceToAnimate) and not Model.Model:FindFirstChild("MaliceBreak") then
		self:Animate(Model, Animation)
		return
	end
	self:SnapState(Model, Animation)
end

function self:PartHasInteractableCD(Model)
	if game:GetService("CollectionService"):HasTag(Player, "IsSession") then
		return
	end
	if not Model then
		return
	end
	local ClickDetector = Model:FindFirstChildWhichIsA("ClickDetector")
	local StateClick = ClickDetector and self.StateInputs[ClickDetector.Name]
	if ClickDetector and StateClick and ClickDetector:IsDescendantOf(game:GetService("Workspace").Interactables) and Player:DistanceFromCharacter(Model.Position) <= ClickDetector.MaxActivationDistance + 0.5 then
		local ClickParent = ClickDetector.Parent.Parent
		local y = 1 - 1
		while ClickParent.Parent ~= game:GetService("Workspace").Interactables do
			ClickParent = ClickParent.Parent
			if 0 <= 1 then
				if not (y < 20) then
					break
				end
			elseif not (y > 20) then
				break
			end
			y = y + 1			
		end
		return ClickDetector, ClickParent, StateClick
	end
end


function self:ModelIsBusy(Model)
	if not Model then
		warn("ModelIsBusy no Model")
	end
	return Model.Archivable and not Model:FindFirstChild("Progress")
end


function ModelStateListener(Model)
	Model.Model:GetPropertyChangedSignal("Name"):Connect(function()
		local v39 = Model.Model.Name:split("|")
		Model.State = v39[2]
		Model.LastStateTrigger = v39[3]
		if Model.LastStateTrigger ~= "" then
			self:DoState(Model, Model.LastStateTrigger)
		end
	end)
end

function self:SetInteractableClient(Model)
	local Data1 = {}
	local DataName = Model.Name:split("|")
	self.Data[DataName[1]] = Data1
	self.Data2[Model] = Data1
	Data1.Model = Model
	Data1.State = DataName[2]
	Data1.LastStateTrigger = ""
	Data1.AnimateId = 0
	Data1.Animatables = {}
	Data1.DistParts = {}
	if Model.PrimaryPart then
		Data1.Animatables[Model.PrimaryPart.Name] = Model
	end
	for _, Model in pairs(Model:GetDescendants()) do
		if Model:IsA("Model") and Model.PrimaryPart then
			Data1.Animatables[Model.PrimaryPart.Name] = Model
		elseif Model:IsA("NumberValue") and Model.Name == "DistPart" then
			table.insert(Data1.DistParts, Model.Parent)
			Model.Parent = nil
		end
	end
	if #Data1.DistParts == 0 then
		if Model.PrimaryPart and not Model:FindFirstChild("DistPart", true) then
			table.insert(Data1.DistParts, Model.PrimaryPart)
			return
		end
		for _, Model in pairs(Model:GetDescendants()) do
			if Model:IsA("Model") and Model.PrimaryPart then
				table.insert(Data1.DistParts, Model.PrimaryPart)
				return
			end
		end
	end
end

function self:SnapState(Model, States)
	local OldState, NewState = unpack(States:split("->"))
	local StateTrigger = self.States[Model.ModelType]
	if not StateTrigger then
		StateTrigger = "VillageDoor"
		warn(Model.ModelType .. " No stateData")
	end
	if StateTrigger[States] and StateTrigger[States].SameState then
		return
	end
	local State = StateTrigger[NewState]
	if not State then
		warn("no stateData", Model.ModelType, NewState)
	end
	if not Model.Model then
		warn("snapstate no model")
		return
	end
	self:Anchor(Model, false)
	local Data = nil
	if Model.Model:FindFirstChild("MaliceBreak") then
		Data = {}
		for i, CFramez in pairs(State) do
			if i ~= "Function" and i ~= "Progress" then
				local To = Model.CFrames[i][CFramez]
				local Animated = Model.Animatables[i]
				if To and not To.root and Animated and Animated.PrimaryPart then
					Data[Animated.PrimaryPart] = Animated.PrimaryPart.CFrame
				end
			end
		end
	end
	for i, Function in pairs(State) do
		if i == "Function" then
			Function(Model, NewState)
		elseif i == "Progress" then
			Model.Model.Progress.Value = Function
		else
			local CFramez = Model.CFrames[i][Function]
			local Animates = Model.Animatables[i]
			if not CFramez then
				warn("Interactable: NO CFRAMEDATA : ", NewState, i, Function)
				if Animates then
					warn("- " .. Animates:GetFullName())
					if Animates.PrimaryPart then
						warn("- " .. Animates.PrimaryPart.Name .. " " .. tostring(Animates.PrimaryPart.Position))
					end
				end
			elseif CFramez.root then
				Animates.PrimaryPart.M.C0 = CFramez.rootCF * CFramez.targ
			else
				if not Animates then
					warn("Interactable: No Model ", Model.ModelType, i, Model.Model)
				end
				if not Animates.PrimaryPart then
					warn("Interactable No PrimaryPart: ", Animates, i, Model.ModelType, NewState)
				else
					Animates.PrimaryPart.CFrame = CFramez.rootCF * CFramez.targ
				end
			end
		end	
	end
	if Data then
		for i, NewCF in pairs(Data) do
			i.CFrame = NewCF
		end
	end
	self:Anchor(Model, true)
end

function self:GetMainRootStatesCFrame(Model, StatesCF)
	local ModelType = self.States[Model.ModelType]
	if not ModelType then
		warn(Model.ModelType .. " No stateData x")
	end
	local Data = {}
	for i, CF in pairs(ModelType[StatesCF]) do
		if i ~= "Function" and i ~= "Progress" then
			local CFrames = Model.CFrames[i][CF]
			local Animateable = Model.Animatables[i]
			if CFrames and not CFrames.root and Animateable and Animateable.PrimaryPart then
				Data[Animateable.PrimaryPart] = CFrames.rootCF * CFrames.targ
			end
		end
	end
	return Data
end

function PlaySoundInteractable(Name, Data, Time, Percent)
	Library:FastSpawn(function()
		task.wait(Time)
		for _, To in pairs(Data) do
			if To:FindFirstChild(Name) then
				if To[Name]:IsA("Sound") then
					To[Name].Parent = nil
				end
			end
			SoundCoreAPI:PlayClient({
				Name = Name, 
				Parent = To, 
				PercentPosition = Percent and 1 - Percent or nil
			})		
		end
	end)
end

function self:Animate(AnimateModel, States)
	local OldState, NewState = unpack(States:split("->"))
	AnimateModel.AnimateId = tick()
	local AnimatedId = AnimateModel.AnimateId
	local States = self.States[AnimateModel.ModelType]
	local Animation = States[OldState .. "->" .. NewState]
	local Function = States[NewState].Function
	if not Animation.Animation then
		return
	end
	local Time = 1
	if Animation.Progressive then
		Time = Animation.Progressive.To == 1 and 1 - AnimateModel.Model.Progress.Value or AnimateModel.Model.Progress.Value
		Library:TweenProperty("Value", Animation.Progressive.To, AnimateModel.Model.Progress, {
			Time = Animation.Progressive.Time * Time, 
			Style = Enum.EasingStyle.Linear
		})
	end
	if Animation.Sound then
		if Animation.Sound.Name then
			PlaySoundInteractable(Animation.Sound.Name, AnimateModel.DistParts, Animation.Sound.Delay, Time)
		elseif Animation.Sound.Multi then
			for v82, v83 in pairs(Animation.Sound.Multi) do
				PlaySoundInteractable(v83.Name, AnimateModel.DistParts, v83.Delay, Time)
			end
		end
	end
	if Animation.AfterFunction then
		Animation.AfterFunction()
	end
	self:Anchor(AnimateModel, false)
	if Function then
		Function(AnimateModel, NewState)
	end
	for _, Animations in pairs(Animation.Animation) do
		local Tick = 0
		local Player0 = AnimateModel.Animatables[Animations.PartName]
		local Player1 = AnimateModel.CFrames[Animations.PartName][States[NewState][Animations.PartName]]
		Library:FastSpawn(function()
			if Animations.Delay and Animations.Delay > 0 then
				task.wait(Animations.Delay)
			end
			if AnimatedId ~= AnimateModel.AnimateId then
				return
			end
			local Ticky = Time
			if Animations.ExcludeProgress then
				Ticky = 1
			else
				Ticky = Time
			end
			local AnimationTime = (Animations.AnimTime or Animations.Time) * Ticky
			local Tock = 0
			if Animations.Delay then
				Tock = Animations.Delay > 0 and Animations.Delay or 0
			else
				Tock = 0
			end
			Tick = math.max(Tick, AnimationTime + Tock)
			self:AnimateModel(AnimateModel, Player0, AnimationTime, Player1, Animations)
		end)
	end
	task.delay(0 + 0.1, function()
		if AnimatedId ~= AnimateModel.AnimateId then
			return
		end
		self:Anchor(AnimateModel, true)
	end)
end

function AngleTween(AnimatedId, Animate, CFramez, Distance, CF, Angle)
	local Player3 = 0
	local Player4 = nil
	Player4 = game:GetService("RunService").RenderStepped:Connect(function(Function)
		Player3 = Player3 + Function
		if AnimatedId.AnimateId == Animate then
			if Distance < Player3 then
				Player4:Disconnect()
				return
			end
		else
			Player4:Disconnect()
			return
		end
		CFramez.CFrame = CF.rootCF * CFrame.Angles(math.rad((Library.Easing:InOutSine(Player3, Angle.AngleTween.From[1], Angle.AngleTween.To[1] - Angle.AngleTween.From[1], Distance))), 0, 0)
	end)
end

function self:AnimateModel(Animation, Model, Time, CF, Style)
	local Data = {
		Time = Time, 
		Style = Enum.EasingStyle[Style.Style or "Quad"], 
		Direction = Enum.EasingDirection[Style.Direction or "Out"], 
		Repeat = Style.Repeat, 
		Reverse = Style.Reverse
	}
	local NewCF = CF.rootCF * CF.targ
	if CF.root then
		Library:TweenProperty("C0", NewCF, Model.PrimaryPart.M, Data)
		return
	end
	if Style.AngleTween then
		AngleTween(Animation, Animation.AnimateId, Model.PrimaryPart, Time, CF, Style)
		return
	end
	game:GetService("TweenService"):Create(Model.PrimaryPart, TweenInfo.new(Data.Time, Data.Style, Data.Direction, Data.Repeat or 0, Data.Reverse or false), {
		CFrame = NewCF
	}):Play()
end

return self
