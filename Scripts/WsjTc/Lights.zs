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
			|| mo is "HzlLightBulb";
	}

	override void ApplyLight(Actor mo)
	{
		if (!GameExtension.LightsOn()) { Dark(mo); return; }

		if (mo is "CotRedLamp")
		{
			Game.AttachLight(mo, 64, 0xFF6040, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0xFF6040, 48);
		}
		else if (mo is "CotLightBulb" || mo is "HzlLightBulb")
		{
			Game.AttachLight(mo, 64, 0xFFF0C8, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0xFFF0C8, 48);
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
}
