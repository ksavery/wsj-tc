// Per-tile textured floors and ceilings for Castle Totenkopf SDL (CTK),
// read from GAMEMAPS.CTK plane 2 before Wolf3D-TC clears it.

class WsjFlatData
{
	Array<int> flats;
	String ext;
	// CTK's map corners (TotenkopfSDL wl_game.cpp SetupGameLevel, wl_def.h ffData*):
	// top-left shade colour / fog, top-right feature flags, bottom-left floor colour and
	// ceiling colour or parallax start page, bottom-right music track
	int shade, features, bottomleft, music;
	int ambdefault; // plane-1 corner (63,63): the default ambience tile (DoAmbience)
}

class WsjFlats : EventHandler
{
	bool painted;

	override void OnRegister()
	{
		SetOrder(100);
	}

	override void WorldLoaded(WorldEvent e)
	{
		painted = false;
		ApplyFlats();
	}

	override void WorldTick()
	{
		if (!painted && level.maptime >= 1) { ApplyFlats(); }
		// FF_POISON (TotenkopfSDL wl_play.cpp PlayLoop): the gas takes 2 health every
		// 2 seconds (TakeSpecialDamage, dam_mutagen)
		ParsedMap pm = WsjTcGame.CurrentMap();
		let data = pm ? WsjFlatData(pm.extdata) : null;
		if (data && (data.features & 0x40) && level.maptime > 0 && level.maptime % 70 == 0)
		{
			let p = players[consoleplayer].mo;
			if (p && p.health > 0) { p.DamageMobj(null, null, 2, 'Poison', DMG_NO_ARMOR); }
		}
	}

	// FF_POISON (TotenkopfSDL wl_play.cpp PlayLoop): the gas eats 2 health every 2 seconds
	void ApplyFlats()
	{
		ParsedMap pm = WsjTcGame.CurrentMap();
		if (!pm) { return; }
		let data = WsjFlatData(pm.extdata);
		if (!data || data.flats.Size() != pm.width * pm.height) { return; }

		painted = true;
		// wl_shade.cpp: a top-left corner colour other than 0 fogs the level in that
		// palette colour, thicker with the high byte (Gas Chamber green 0x65 at 30, Tunnels
		// 0x1F; their MapInfo entries set the density); black shading is left to the TC's
		// distance shading
		int shadecol = data.shade & 0xFF, fog = data.shade >> 8;
		if (shadecol && fog)
		{
			Color c = CtkPalette(shadecol);
			for (int i = 0; i < level.sectors.Size(); i++) { level.sectors[i].SetFade(c); }
		}
		// FF_PARALLAXSKY: DrawParallax draws the 16 pages from the bottom-left corner's high
		// byte before the textured ceilings, so tiles without a ceiling texture show the sky
		TextureID sky;
		if ((data.features & 0x02) && (data.bottomleft >> 8) > 0)
		{
			sky = TexMan.CheckForTexture(String.Format("CTKSKY%d", data.bottomleft >> 8), TexMan.Type_Any);
			if (sky.IsValid()) { level.ChangeSky(sky, sky); }
		}
		for (int i = 0; i < level.sectors.Size(); i++)
		{
			Sector sec = level.sectors[i];
			Vector2 grid = ParsedMap.CoordsToGrid(sec.centerspot);
			int gx = int(grid.x);
			int gy = int(grid.y);
			if (gx < 0 || gx >= pm.width || gy < 0 || gy >= pm.height) { continue; }

			int word = data.flats[gy * pm.width + gx];
			if (sky.IsValid() && !((word >> 8) & 0xFF) && pm.planes[0][gy * pm.width + gx] >= 107)
			{
				sec.SetTexture(Sector.ceiling, skyflatnum);
			}
			if (!word) { continue; }

			int fTile = word & 0xFF;
			int cTile = (word >> 8) & 0xFF;
			if (fTile > 0)
			{
				TextureID ftex = TexMan.CheckForTexture(String.Format("%s/Wall%04d", data.ext, fTile), TexMan.Type_Any);
				if (ftex.IsValid()) { sec.SetTexture(Sector.floor, ftex); }
			}
			if (cTile > 0 && cTile < 0xFF)
			{
				TextureID ctex = TexMan.CheckForTexture(String.Format("%s/Wall%04d", data.ext, cTile), TexMan.Type_Any);
				if (ctex.IsValid()) { sec.SetTexture(Sector.ceiling, ctex); }
			}
		}
	}

	static Color CtkPalette(int i)
	{
		static const int pal[] = { 0x000000, 0x0000A8, 0x00A800, 0x00A8A8, 0xA80000, 0xA800A8, 0xA85400, 0xA8A8A8, 0x545454, 0x5454FC, 0x54FC54, 0x54FCFC, 0xFC5454, 0xFC54FC, 0xFCFC54, 0xFCFCFC, 0xECECEC, 0xDCDCDC, 0xD0D0D0, 0xC0C0C0, 0xB4B4B4, 0xA8A8A8, 0x989898, 0x8C8C8C, 0x7C7C7C, 0x707070, 0x646464, 0x545454, 0x484848, 0x383838, 0x2C2C2C, 0x202020, 0xFC0000, 0xEC0000, 0xE00000, 0xD40000, 0xC80000, 0xBC0000, 0xB00000, 0xA40000, 0x980000, 0x880000, 0x7C0000, 0x700000, 0x640000, 0x580000, 0x4C0000, 0x400000, 0xFCD8D8, 0xFCB8B8, 0xFC9C9C, 0xFC7C7C, 0xFC5C5C, 0xFC4040, 0xFC2020, 0xFC0000, 0xFCA85C, 0xFC9840, 0xFC8820, 0xFC7800, 0xE46C00, 0xCC6000, 0xB45400, 0x9C4C00, 0xFCFCD8, 0xFCFCB8, 0xFCFC9C, 0xFCFC7C, 0xFCF85C, 0xFCF440, 0xFCF420, 0xFCF400, 0xE4D800, 0xCCC400, 0xB4AC00, 0x9C9C00, 0x848400, 0x706C00, 0x585400, 0x404000, 0x688070, 0x5C7464, 0x506858, 0x445C4C, 0x385040, 0x2C4434, 0x203828, 0x142C1C, 0xD8FCD8, 0xBCFCB8, 0x9CFC9C, 0x80FC7C, 0x60FC5C, 0x40FC40, 0x20FC20, 0x00FC00, 0x00FC00, 0x00EC00, 0x00E000, 0x00D400, 0x04C800, 0x04BC00, 0x04B000, 0x04A400, 0x049800, 0x048800, 0x047C00, 0x047000, 0x046400, 0x045800, 0x044C00, 0x044000, 0xD8FCFC, 0xB8FCFC, 0x9CFCFC, 0x7CFCF8, 0x5CFCFC, 0x40FCFC, 0x20FCFC, 0x00FCFC, 0x00E4E4, 0x00CCCC, 0x00B4B4, 0x009C9C, 0x008484, 0x007070, 0x005858, 0x004040, 0x5CBCFC, 0x40B0FC, 0x20A8FC, 0x009CFC, 0x008CE4, 0x007CCC, 0x006CB4, 0x005C9C, 0xD8D8FC, 0xB8BCFC, 0x9C9CFC, 0x7C80FC, 0x5C60FC, 0x4040FC, 0x2024FC, 0x0004FC, 0x0000FC, 0x0000EC, 0x0000E0, 0x0000D4, 0x0000C8, 0x0000BC, 0x0000B0, 0x0000A4, 0x000098, 0x000088, 0x00007C, 0x000070, 0x000064, 0x000058, 0x00004C, 0x000040, 0x282828, 0xFCE034, 0xFCD424, 0xFCCC18, 0xFCC008, 0xFCB400, 0x003800, 0x002800, 0x9800E4, 0x8000CC, 0x7400B4, 0x60009C, 0x500084, 0x440070, 0x340058, 0x280040, 0xFCD8FC, 0xFCB8FC, 0xFC9CFC, 0xFC7CFC, 0xFC5CFC, 0xFC40FC, 0xFC20FC, 0xFC00FC, 0xE000E4, 0xC800CC, 0xB400B4, 0x9C009C, 0x840084, 0x6C0070, 0x580058, 0x400040, 0xFCE8DC, 0xFCE0D0, 0xFCD8C4, 0xFCD4BC, 0xFCCCB0, 0xFCC4A4, 0xFCBC9C, 0xFCB890, 0xFCB080, 0xFCA470, 0xFC9C60, 0xF0945C, 0xE88C58, 0xDC8854, 0xD08050, 0xC87C4C, 0xBC7848, 0xB47044, 0xA86840, 0xA0643C, 0x9C6038, 0x905C34, 0x885830, 0x80502C, 0x744C28, 0x6C4824, 0x5C4020, 0x543C1C, 0x483818, 0x403018, 0x382C14, 0x28200C, 0x600064, 0x006464, 0x006060, 0x00001C, 0x00002C, 0x302410, 0x480048, 0x500050, 0x000034, 0x1C1C1C, 0x4C4C4C, 0x5C5C5C, 0x404040, 0x303030, 0x343434, 0xD8F4F4, 0xB8E8E8, 0x9CDCDC, 0x74C8C8, 0x48C0C0, 0x20B4B4, 0x20B0B0, 0x00A4A4, 0x009898, 0x008C8C, 0x008484, 0x007C7C, 0x007878, 0x007474, 0x007070, 0x006C6C, 0x980088 };
		int v = pal[clamp(i, 0, 255)];
		return Color(255, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF);
	}
}
