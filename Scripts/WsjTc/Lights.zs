// Dynamic lighting & sector shading for the WSJ TC (COT, EIS, CTK). The TC's own
// lamps are handled by WolfModLighting (their light stays, plus a soft boost);
// these are Coming of the Storm's own light sources.
class WsjTcLights : WolfModLighting
{
	override bool Active() { return WsjTcGame.Playing(); }
	override String ShadeCVarName() { return "wsj_tc_shadestrength"; }

	// Ceiling lamps with a floor pool drawn in (found by their sprite rows)
	override String PoolSprites()
	{
		String fam = WsjTcGame.CurrentFamily();
		if (fam == "COT") { return "LIT3A0 LIT5A0 C034H0 C034I0"; }
		if (fam == "EIS" || fam == "CTO") { return "LIT3A0 LIT5A0 POT2A0"; }
		if (fam == "HZL") { return "LIT3A0 LIT5A0 POT1A0 POT2A0 H025P0 H025Y0"; }
		return "";
	}
	override String PoolDataSet()
	{
		ParsedMap pm = WsjTcGame.CurrentMap();
		return pm ? GameExtension.GetDataSet(pm.extension) : "";
	}

	override bool IsEmitter(Actor mo)
	{
		return mo is "CotCandelabra" || mo is "CotLightBulb" || mo is "CotRedLamp"
			|| mo is "CotTorch1" || mo is "CotTorch2" || mo is "CotCandles"
			|| mo is "CotAcidPool" || mo is "CotTeslaCoil" || mo is "CotPortalBall"
			|| mo is "HzlLightBulb" || mo is "CtkLightBulb" || mo is "CtkGlowStove"
			|| IsPoolLamp(mo)
			|| (WsjTcGame.CurrentFamily() == "CTK" && IsTCLamp(mo));
	}

	// Ceiling lamps the games put on stock object numbers whose TC classes are not
	// lamps (their sprites are in PoolSprites): object 67 in Eisenritter and
	// Totenkopf 1.2 (TC HangingUtensils), object 38 in Hohe Zahlung (TC
	// KitchenUtensils) and its tile 102
	static bool IsPoolLamp(Actor mo)
	{
		String fam = WsjTcGame.CurrentFamily();
		if (fam == "EIS" || fam == "CTO") { return mo.GetClass() == "HangingUtensils"; }
		if (fam == "HZL") { return mo.GetClass() == "KitchenUtensils" || mo is "HzlStat102"; }
		return false;
	}

	override void ApplyLight(Actor mo)
	{
		if (!GameExtension.LightsOn()) { Dark(mo); mo.A_RemoveLight("Pool"); return; }

		if (IsTCLamp(mo))
		{
			TCLampBoost(mo);
			bool floor = mo is "FloorLamp";
			Color clr = mo is "RedCeilingLight" ? 0xFF9080 : (mo is "GreenCeilingLight" ? 0xE0FFE0 : 0xFFF0C8);
			CtkPool(mo, clr, floor ? 80 : 112, floor ? 36 : 56);
		}
		else if (mo is "CotRedLamp")
		{
			Game.AttachLight(mo, 64, 0xFF6040, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0xFF6040, 48);
		}
		else if (mo is "CtkGlowStove")
		{
			Game.AttachLight(mo, 56, 0xFF8030, (0, 0, 20));
			Boost(mo, 40, 0xFF8030, 20);
		}
		else if (mo is "CotLightBulb" || mo is "HzlLightBulb" || mo is "CtkLightBulb" || IsPoolLamp(mo))
		{
			Game.AttachLight(mo, 64, 0xFFF0C8, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0xFFF0C8, 48);
			if (mo is "CtkLightBulb") { CtkPool(mo, 0xFFF0C8, 112, 56); }
		}
		else if (mo is "CotAcidPool")
		{
			Game.AttachLight(mo, 56, 0x48FF60, (0, 0, 8));
		}
		else if (mo is "CotTeslaCoil")
		{
			Game.AttachLight(mo, 80, 0x60DCFF, (0, 0, 42));
			Boost(mo, 56, 0x60DCFF, 42);
		}
		else if (mo is "CotPortalBall")
		{
			Game.AttachLight(mo, 80, 0xC360FF, (0, 0, 36));
			Boost(mo, 56, 0xC360FF, 36);
		}
		else // candelabras, torches, candles
		{
			Game.AttachLight(mo, 80, 0xFF9030, (0, 0, 44));
			Boost(mo, 56, 0xFF9030, 44);
		}
	}

	// Castle Totenkopf SDL's floors are dark textured tiles, where a lamp's light
	// barely shows: its lamps get a wider, brighter pool on top
	static void CtkPool(Actor mo, Color clr, int radius, double z)
	{
		mo.A_AttachLight("Pool", DynamicLight.PointLight, clr, radius, 0, DynamicLight.LF_ATTENUATE | DynamicLight.LF_DONTLIGHTSELF, (0, 0, z));
	}
}
