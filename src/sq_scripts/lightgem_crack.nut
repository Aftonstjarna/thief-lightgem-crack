// Lightgem Crack mod (ae_lgc.kpf)
// Draws a transparent crack overlay over the lightgem using DarkOverlay's TOverlay API
// whenever Ghost is broken (DrAchDetected != 0) or preview mode is enabled.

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
	m_overlayId = -1;
	m_lastX = -99999;
	m_lastY = -99999;
	m_lastW = -1;
	m_lastH = -1;
	m_lastAlpha = -1;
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

	function Clamp(v, lo, hi) {
		if (v < lo) {
			return lo;
		}
		if (v > hi) {
			return hi;
		}
		return v;
	}

	function Cleanup() {
		if (m_overlayId >= 0) {
			try {
				DarkOverlay.DestroyTOverlayItem(m_overlayId);
			} catch (e) {
			}
			m_overlayId = -1;
		}
		if (m_bmHandle >= 0) {
			try {
				DarkOverlay.FlushBitmap(m_bmHandle);
			} catch (e) {
			}
			m_bmHandle = -1;
		}
		m_lastX = -99999;
		m_lastY = -99999;
		m_lastW = -1;
		m_lastH = -1;
		m_lastAlpha = -1;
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

		local scaleX = Clamp(GetConfigInt("lg_crack_scale_x", 100), 25, 300);
		local scaleY = Clamp(GetConfigInt("lg_crack_scale_y", 100), 25, 300);
		local offX = GetConfigInt("lg_crack_offset_x", 0);
		local offY = GetConfigInt("lg_crack_offset_y", 0);

		local finalW = (gemW * scaleX) / 100;
		local finalH = (gemH * scaleY) / 100;
		if (finalW < 1) {
			finalW = 1;
		}
		if (finalH < 1) {
			finalH = 1;
		}

		local finalX = left + ((gemW - finalW) / 2) + offX;
		local finalY = top + ((gemH - finalH) / 2) + offY;

		return {
			x = finalX,
			y = finalY,
			w = finalW,
			h = finalH,
			cw = W,
			ch = H
		};
	}

	function EnsureOverlay(rect, alpha) {
		if (m_loadFailed) {
			return false;
		}

		if (m_bmHandle < 0) {
			m_bmHandle = DarkOverlay.GetBitmap("lg_crack");
			if (m_bmHandle < 0) {
				m_loadFailed = true;
				print("[LightgemCrack] Failed to load bitmap intrface/lg_crack.");
				return false;
			}
		}

		local created = false;
		if (m_overlayId < 0) {
			m_overlayId = DarkOverlay.CreateTOverlayItemFromBitmap(rect.x, rect.y, alpha, m_bmHandle, 1);
			if (m_overlayId < 0) {
				m_loadFailed = true;
				print("[LightgemCrack] Failed to create TOverlay item for lg_crack.");
				return false;
			}
			DarkOverlay.UpdateTOverlaySize(m_overlayId, rect.w, rect.h);
			m_lastX = rect.x;
			m_lastY = rect.y;
			m_lastW = rect.w;
			m_lastH = rect.h;
			m_lastAlpha = alpha;
			created = true;
		} else {
			local posChanged = (rect.x != m_lastX || rect.y != m_lastY);
			local sizeChanged = (rect.w != m_lastW || rect.h != m_lastH);
			if (posChanged) {
				DarkOverlay.UpdateTOverlayPosition(m_overlayId, rect.x, rect.y);
				m_lastX = rect.x;
				m_lastY = rect.y;
			}
			if (sizeChanged) {
				DarkOverlay.UpdateTOverlaySize(m_overlayId, rect.w, rect.h);
				m_lastW = rect.w;
				m_lastH = rect.h;
			}
			if (alpha != m_lastAlpha) {
				DarkOverlay.UpdateTOverlayAlpha(m_overlayId, alpha);
				m_lastAlpha = alpha;
			}
			if (!m_loggedRect || posChanged || sizeChanged) {
				created = true;
			}
		}

		if (created || !m_loggedRect) {
			m_loggedRect = true;
			print("[LightgemCrack] Canvas " + rect.cw + "x" + rect.ch + " -> gem rect (" + rect.x + ", " + rect.y + ", " + rect.w + "x" + rect.h + ")");
		}

		return true;
	}

	function DrawTOverlay() {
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

			local alpha = Clamp(GetConfigInt("lg_crack_alpha", 220), 0, 255);
			if (EnsureOverlay(rect, alpha)) {
				DarkOverlay.DrawTOverlayItem(m_overlayId);
			}
		} catch (e) {
			print("[LightgemCrack] Error in DrawTOverlay: " + e);
		}
	}
}

g_LightgemCrackOverlay <- LightgemCrackOverlay();
DarkOverlay.AddHandler(g_LightgemCrackOverlay);
print("[LightgemCrack] Lightgem Crack v0.1.0 registered.");
