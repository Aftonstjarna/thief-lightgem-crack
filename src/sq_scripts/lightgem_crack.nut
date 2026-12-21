// Lightgem Crack mod (ae_lgc.kpf)
// Draws a transparent crack overlay over the lightgem using DarkOverlay.DrawBitmap
// in DrawHUD() with intrface/lg_crack.mtl (ui_scale 90 28) whenever Ghost is broken
// (DrAchDetected != 0) or preview mode is enabled, and optionally plays a one-shot
// glass-shatter sound (snd/sfx/lg_crack.wav) when Ghost breaks during gameplay.

if ("g_LightgemCrackOverlay" in getroottable() && g_LightgemCrackOverlay != null) {
	try {
		g_LightgemCrackOverlay.Cleanup();
	} catch (e) {
	}
	try {
		DarkOverlay.RemoveHandler(g_LightgemCrackOverlay);
	} catch (e) {
	}
	g_LightgemCrackOverlay = null;
}

g_LightgemCrackState <- {
	bmHandle = -1,
	lastPlayer = 0,
	lastSimTime = -1,
	loggedRect = false,
	loadFailed = false,
	initialized = false,
	wasGhostBroken = false,
	soundPreloaded = false
};

class LightgemCrackOverlay extends IDarkOverlayHandler {
	function GetConfigInt(name, defaultVal) {
		if (Engine.ConfigIsDefined(name)) {
			local v = int_ref();
			Engine.ConfigGetInt(name, v);
			return v.tointeger();
		}
		return defaultVal;
	}

	function Cleanup() {
		local st = g_LightgemCrackState;
		if (st.bmHandle >= 0) {
			try {
				DarkOverlay.FlushBitmap(st.bmHandle);
			} catch (e) {
			}
			st.bmHandle = -1;
		}
		st.loggedRect = false;
		st.loadFailed = false;
		st.initialized = false;
		st.wasGhostBroken = false;
		st.soundPreloaded = false;
	}

	function ComputeLightgemRect() {
		local wRef = int_ref();
		local hRef = int_ref();
		Engine.GetCanvasSize(wRef, hRef);
		local W = wRef.tointeger();
		local H = hRef.tointeger();
		if (W <= 0 || H <= 0) {
			return null;
		}

		local bottom = ((1.0 - 0.0020833334) * H).tointeger();
		if (bottom > H - 1) {
			bottom = H - 1;
		}
		local gemH = (H * 0.06).tointeger();
		local top = bottom - gemH;
		local x1 = (W * 275) / 640;
		local x2 = (W * 365) / 640;
		local left = x1;
		local gemW = x2 - x1;

		if (W * 3 > H * 4) {
			local w43 = (4 * H) / 3;
			local halfW = (((w43 * 365) / 640) - ((w43 * 275) / 640)) / 2;
			local centerX = (x1 + x2) / 2;
			left = centerX - halfW;
			gemW = halfW * 2;
		}

		return {
			x = left,
			y = top,
			w = gemW,
			h = gemH,
			cw = W,
			ch = H
		};
	}

	function EnsureBitmap() {
		local st = g_LightgemCrackState;
		if (st.loadFailed) {
			return false;
		}

		if (st.bmHandle < 0) {
			st.bmHandle = DarkOverlay.GetBitmap("lg_crack");
			if (st.bmHandle < 0) {
				st.bmHandle = DarkOverlay.GetBitmap("lg_crack.png");
			}
			if (st.bmHandle < 0) {
				st.loadFailed = true;
				print("[LightgemCrack] Failed to load bitmap intrface/lg_crack.");
				return false;
			}
		}

		return true;
	}

	function PreloadCrackSound() {
		local st = g_LightgemCrackState;
		if (st.soundPreloaded) {
			return;
		}
		st.soundPreloaded = true;
		try {
			Sound.PreLoad("lg_crack");
		} catch (e) {
			print("[LightgemCrack] Failed to preload crack sound: " + e);
		}
	}

	function PlayCrackSound(player) {
		local played = false;
		try {
			played = Sound.PlayAmbient(player, "lg_crack");
		} catch (e) {
			print("[LightgemCrack] Failed to play crack sound: " + e);
			return;
		}
		if (played) {
			print("[LightgemCrack] Played crack sound (lg_crack).");
		} else {
			print("[LightgemCrack] Sound.PlayAmbient returned false for lg_crack.");
		}
	}

	function DrawHUD() {
		try {
			local player = Object.Named("Player");
			if (!player || !Object.Exists(player)) {
				return;
			}

			local st = g_LightgemCrackState;
			local simTime = Engine.SimTime();
			local reloaded = (player != st.lastPlayer || simTime < st.lastSimTime || (st.lastSimTime >= 0 && simTime - st.lastSimTime > 5000));
			if (reloaded) {
				Cleanup();
			}
			st.lastPlayer = player;
			st.lastSimTime = simTime;

			local enabled = GetConfigInt("lg_crack_enabled", 1) != 0;
			local soundEnabled = GetConfigInt("lg_crack_sound", 1) != 0;
			local ghostBroken = Quest.Exists("DrAchDetected") && Quest.Get("DrAchDetected") != 0;

			if (enabled && soundEnabled) {
				PreloadCrackSound();
			}

			if (!st.initialized) {
				st.initialized = true;
				st.wasGhostBroken = ghostBroken;
			} else if (ghostBroken && !st.wasGhostBroken) {
				st.wasGhostBroken = true;
				if (enabled && soundEnabled) {
					PlayCrackSound(player);
				}
			} else if (!ghostBroken && st.wasGhostBroken) {
				st.wasGhostBroken = false;
			}

			if (!enabled) {
				return;
			}

			local hudHidden = (Engine.ConfigIsDefined("inv_enabled") && GetConfigInt("inv_enabled", 1) == 0) || (Quest.Exists("HideInterface") && Quest.Get("HideInterface") != 0);
			if (hudHidden) {
				return;
			}

			local preview = GetConfigInt("lg_crack_preview", 0) != 0;
			if (!ghostBroken && !preview) {
				return;
			}

			local rect = ComputeLightgemRect();
			if (rect == null) {
				return;
			}

			if (!EnsureBitmap()) {
				return;
			}

			local bwRef = int_ref();
			local bhRef = int_ref();
			DarkOverlay.GetBitmapSize(st.bmHandle, bwRef, bhRef);
			local bw = bwRef.tointeger();
			local bh = bhRef.tointeger();

			local offX = GetConfigInt("lg_crack_offset_x", 0);
			local offY = GetConfigInt("lg_crack_offset_y", 0);
			local drawX = rect.x + ((rect.w - bw) / 2) + offX;
			local drawY = rect.y + ((rect.h - bh) / 2) + offY;

			if (!st.loggedRect) {
				st.loggedRect = true;
				print("[LightgemCrack] Canvas " + rect.cw + "x" + rect.ch + " -> gem rect (" + rect.x + ", " + rect.y + ", " + rect.w + "x" + rect.h + "), bitmap " + bw + "x" + bh + " at (" + drawX + ", " + drawY + ")");
			}

			DarkOverlay.DrawBitmap(st.bmHandle, drawX, drawY);
		} catch (e) {
			print("[LightgemCrack] Error in DrawHUD: " + e);
		}
	}
}

g_LightgemCrackOverlay <- LightgemCrackOverlay();
DarkOverlay.AddHandler(g_LightgemCrackOverlay);
print("[LightgemCrack] Lightgem Crack v1.1.0 registered.");
