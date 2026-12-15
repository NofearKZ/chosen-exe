--!strict
--[[
	Client bootstrap (StarterPlayerScripts.Client).
	Starts every controller in order. Add new controllers here, not as separate
	LocalScripts, so start order stays explicit. One failing controller does not
	stop the others.
]]

local Controllers = script.Controllers

local ORDER = {
	"SettingsController",
	"WorldMoodController",
	"WildfireController",
	"GreenHillWorldController",
	"MovementController",
	"InteractionController",
	"AltarQTEClient",
	"HUDController",
	"DraftUIController",
	"MainMenuController",
	"LobbyController",
	"TutorialController",
	"AudioVFXController",
	"SuperMoveVFX",
	"WorldAnimator",
	"LobbyWorldController",
	"PropAnimator",
	"WaterController",
	"CameraFeelController",
	"HitFeedbackController",
	"ShiftLockController",
	"SpectatorController",
	"AnimationController",
	"TouchControlsController",
	"SnareController",
	"AdminPanelController",
}

for _, name in ORDER do
	local moduleScript = Controllers:FindFirstChild(name)
	if moduleScript == nil or not moduleScript:IsA("ModuleScript") then
		warn(`[Client] missing controller {name}`)
		continue
	end
	local ok, err = pcall(function()
		local controller = (require :: any)(moduleScript)
		controller.Start()
	end)
	if not ok then
		warn(`[Client] {name} failed to start: {err}`)
	end
end
