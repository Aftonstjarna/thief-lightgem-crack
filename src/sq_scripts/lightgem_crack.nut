// Lightgem Crack mod (ae_lgc.kpf)
// Draws a transparent crack overlay over the lightgem using DarkOverlay.DrawBitmap
// in DrawHUD() with intrface/lg_crack.mtl (ui_scale 90 28) whenever Ghost is broken
// (DrAchDetected != 0) or preview mode is enabled.

if ("g_LightgemCrackOverlay" in getroottable() && g_LightgemCrackOverlay != null) {
	try {
		g_LightgemCrackOverlay.Cleanup();
		DarkOverlay.RemoveHandler(g_LightgemCrackOverlay);
	} catch (e) {
	}
	g_LightgemCrackOverlay = null;
}

class LightgemCrackOverlay extends IDarkOverlayHandler {
	m_bmHandle = -1;
	m_lastPlayer = 0;
	m_lastSimTime = -1;
	m_loggedRect = false;
	m_loadFailed = false;

	function GetConfigInt(name, defaultVal) {
		if (Engine.ConfigIsDefined(name)) {
			local v = int_ref();
			Engine.ConfigGetInt(name, v);
			return v.tointeger();
		}
		return defaultVal;
	}

	function Cleanup() {
		if (m_bmHandle >= 0) {
			try {
				DarkOverlay.FlushBitmap(m_bmHandle);
			} catch (e) {
			}
			m_bmHandle = -1;
		}
		m_loggedRect = false;
		m_loadFailed = false;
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
		if (m_loadFailed) {
			return false;
		}

		if (m_bmHandle < 0) {
			m_bmHandle = DarkOverlay.GetBitmap("lg_crack");
			if (m_bmHandle < 0) {
				m_bmHandle = DarkOverlay.GetBitmap("lg_crack.png");
			}
			if (m_bmHandle < 0) {
				m_loadFailed = true;
				print("[LightgemCrack] Failed to load bitmap intrface/lg_crack.");
				return false;
			}
		}

		return true;
	}

	function DrawHUD() {
		try {
			local player = Object.Named("Player");
			if (!player || !Object.Exists(player)) {
				return;
			}

			local simTime = Engine.SimTime();
			local reloaded = (player != m_lastPlayer || simTime < m_lastSimTime || (m_lastSimTime >= 0 && simTime - m_lastSimTime > 5000));
			if (reloaded) {
				Cleanup();
			}
			m_lastPlayer = player;
			m_lastSimTime = simTime;

			if (GetConfigInt("lg_crack_enabled", 1) == 0) {
				return;
			}

			if (Engine.ConfigIsDefined("inv_enabled") && GetConfigInt("inv_enabled", 1) == 0) {
				return;
			}

			local ghostBroken = Quest.Exists("DrAchDetected") && Quest.Get("DrAchDetected") != 0;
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
			DarkOverlay.GetBitmapSize(m_bmHandle, bwRef, bhRef);
			local bw = bwRef.tointeger();
			local bh = bhRef.tointeger();

			local offX = GetConfigInt("lg_crack_offset_x", 0);
			local offY = GetConfigInt("lg_crack_offset_y", 0);
			local drawX = rect.x + ((rect.w - bw) / 2) + offX;
			local drawY = rect.y + ((rect.h - bh) / 2) + offY;

			if (!m_loggedRect) {
				m_loggedRect = true;
				print("[LightgemCrack] Canvas " + rect.cw + "x" + rect.ch + " -> gem rect (" + rect.x + ", " + rect.y + ", " + rect.w + "x" + rect.h + "), bitmap " + bw + "x" + bh + " at (" + drawX + ", " + drawY + ")");
			}

			DarkOverlay.DrawBitmap(m_bmHandle, drawX, drawY);
		} catch (e) {
			print("[LightgemCrack] Error in DrawHUD: " + e);
		}
	}
}

g_LightgemCrackOverlay <- LightgemCrackOverlay();
DarkOverlay.AddHandler(g_LightgemCrackOverlay);
print("[LightgemCrack] Lightgem Crack v0.1.0 registered.");
