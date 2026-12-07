// Coming of the Storm's night sky and rain. CSTORM.EXE VGAClearScreen draws PaintStars (400
// stars turning with the view and the _moon picture) instead of the ceiling colour on the
// maps whose levelSkyState (DS:0x13C6) is set, and ThreeDRefresh adds PaintRain where it is
// 2 and PaintSnow where it is 3: map 1 (2: stars, moon and rain) and map 18 (1: stars and
// moon). Every open tile's ceiling shows the sky; rain falls as streaks around the player.
class CotSky : EventHandler
{
	bool done;
	int weather;

	override void WorldLoaded(WorldEvent e) { done = false; weather = 0; }

	override void WorldTick()
	{
		if (!done && level.maptime >= 1) { Setup(); }
		if (weather < 2) { return; }
		PlayerPawn p = players[consoleplayer].mo;
		if (!p) { return; }
		for (int k = 0; k < 64; k++)
		{
			Vector2 at = p.pos.xy + (frandom(-640, 640), frandom(-640, 640));
			Sector s = level.PointInSector(at);
			if (!s || s.GetTexture(Sector.ceiling) != skyflatnum) { continue; }
			FSpawnParticleParams rain;
			rain.color1 = weather == 3 ? 0xF0F0F8 : 0xC8C8D0;
			rain.style = weather == 3 ? STYLE_Normal : STYLE_Add;
			rain.flags = SPF_FULLBRIGHT;
			rain.lifetime = weather == 3 ? 70 : 16;
			rain.size = weather == 3 ? 2.5 : 2.0;
			rain.pos = (at, s.ceilingplane.ZAtPoint(at) - 2);
			rain.vel = weather == 3 ? (frandom(-0.4, 0.4), frandom(-0.4, 0.4), -1.2) : (0, 0, -10);
			rain.startalpha = weather == 3 ? 1.0 : 0.6;
			rain.fadestep = weather == 3 ? 0 : -1;
			level.SpawnParticle(rain);
		}
	}

	void Setup()
	{
		done = true;
		ParsedMap pm = WsjTcGame.CurrentMap();
		if (!pm || WsjTcGame.Family(pm.extension) != "COT") { return; }
		int slot = pm.mapnum - WsjTcGame.MapBase("COT") - 1;
		static const int skystate[] = { 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0 };
		if (slot < 0 || slot >= 19 || !skystate[slot]) { return; }
		weather = skystate[slot];
		TextureID sky = TexMan.CheckForTexture("COTSTARS", TexMan.Type_Any);
		if (!sky.IsValid()) { return; }
		level.ChangeSky(sky, sky);
		TextureID none = TexMan.CheckForTexture("-", TexMan.Type_Any);
		for (int i = 0; i < level.sectors.Size(); i++)
		{
			Sector sec = level.sectors[i];
			if (sec.GetTexture(Sector.ceiling) == none) { continue; }
			if (sec.floorplane.ZatPoint(sec.centerspot) >= sec.ceilingplane.ZatPoint(sec.centerspot)) { continue; }
			sec.SetTexture(Sector.ceiling, skyflatnum);
		}
	}
}
