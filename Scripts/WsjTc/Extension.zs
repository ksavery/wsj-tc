// WSJ TC (Coming of the Storm, Project: Eisenritter, Castle Totenkopf SDL) GameExtension hooks.
class WsjTcExtension : GameExtension
{
	override bool Handles(String ext) { return WsjTcGame.IsGame(ext); }

	// The weapon cheats give each game its own weapons only: the ones its maps, enemies
	// and start hand out (not the other games', the stock ones it swaps out, or pickup
	// variants of a weapon it already has)
	override bool CheatWeapon(String game, Class<Weapon> cls)
	{
		String nm = cls.GetClassName();
		String pre = nm.Left(3);
		switch (Name(ActiveExt(game)))
		{
			case 'COT': return pre ~== "Cot";
			case 'CTK': return pre ~== "Ctk" && !(nm.Mid(nm.Length() - 4) ~== "Drop");
			case 'CTO': return pre ~== "Cto" || cls == "WolfKnife" || cls == "WolfPistol";
			case 'EIS': return pre ~== "Eis" || cls == "WolfKnife" || cls == "WolfPistol" || cls == "WolfMachineGun" || cls == "WolfChaingun";
			case 'HZL': return cls == "WolfKnife" || cls == "HzlPistolPickup" || cls == "HzlMachineGun" || cls == "HzlChaingun" || cls == "HzlStenGun";
		}
		return true;
	}

	override void ListGames(in out Array<String> exts)
	{
		exts.Push("COT");
		exts.Push("EIS");
		exts.Push("CTK");
		exts.Push("CTO");
		exts.Push("HZL");
	}

	override bool IsDefault() { return true; }
	override String DataSet(String ext) { return WsjTcGame.Family(ext); }
	override String Title(String ext) { return WsjTcGame.Title(ext); }

	override String ShortTitle(String title)
	{
		switch (Name(title))
		{
			case 'Coming of the Storm': return "COTS";
			case 'Project: Eisenritter': return "EIS";
			case 'Castle Totenkopf SDL': return "CTK";
			case 'Castle Totenkopf v1.2': return "CTO";
			case 'Operation: Heimzahlung': return "HZL";
		}
		return "";
	}
	override String HighScorePrefix(String game) { return WsjTcGame.IsGame(game) ? "wsj_highscore_" .. game.MakeLower() .. "_" : ""; }
	override int GameType(String ext) { return WsjTcGame.GameType(ext); }
	override int MapNumber(String ext, int slot) { return WsjTcGame.MapNumber(ext, slot); }

	// --- Menus, Intro & Per-Game Presentation -------------------------------

	override bool SkipIntro(String game) { return true; }
	override bool ReadThis(String game) { return true; }
	override int Episode(String game) { return WsjTcGame.IsGame(game) ? 9 : -1; } // the TC's LEVEL episode; 0 is Wolf3D Episode 1

	static clearscope String ActiveExt(String game)
	{
		String fam = WsjTcGame.Family(game);
		if (fam.Length()) { return fam; }
		fam = WsjTcGame.CurrentFamily();
		if (fam.Length()) { return fam; }
		fam = WsjTcGame.Family(g_modgame);
		return fam.Length() ? fam : "COT";
	}

	override String IntroGraphic(String game, String which)
	{
		String ext = ActiveExt(game);
		if (ext == "CTK")
		{
			switch (Name(which))
			{
				case 'title': return "CTKV0068";
				case 'credits': return "CTKV0070";
			}
			return "";
		}
		// COT and EIS share standard Wolf3D 1.4 VGAGRAPH title/credits slots
		switch (Name(which))
		{
			case 'title': return ext .. "V0087";
			case 'credits': return ext .. "V0089";
		}
		return "";
	}

	override TextureID MenuTexture(String game, String name, int usetype)
	{
		String ext = ActiveExt(game);
		if (ext != "CTK")
		{
			int pic = 0;
			switch (Name(name))
			{
				case 'M_MENU': case 'M_OPTIONS': pic = 10; break;
				case 'M_SEL1': pic = 11; break;
				case 'M_SEL2': pic = 12; break;
				case 'M_SELCT0': pic = 13; break;
				case 'M_SELCT1': pic = 14; break;
				case 'SNDMNU_TITLE': pic = 15; break;
				case 'M_CNTRLS':
				case 'M_GCNTRLS': pic = 18; break;
				case 'SKILL1': pic = 19; break;
				case 'SKILL2': pic = 20; break;
				case 'SKILL3': pic = 21; break;
				case 'SKILL4': pic = 22; break;
				case 'OPTMNU_CONTROLS': pic = 26; break;
				case 'M_CUSTOM': pic = 27; break;
				case 'M_LOADGM': pic = 28; break;
				case 'M_SAVEGM': pic = 29; break;
				case 'SCORES': pic = 90; break;
			}
			if (pic > 0)
			{
				TextureID tex = TexMan.CheckForTexture(String.Format("%sV%04d", ext, pic), usetype);
				if (tex.IsValid()) { return tex; }
			}
		}
		else
		{
			// TotenkopfSDL gfxv_wl6.h: its own menu pictures in their own order
			int pic = 0;
			switch (Name(name))
			{
				case 'M_MENU': case 'M_OPTIONS': pic = 7; break; // C_OPTIONSPIC
				case 'M_SEL1': pic = 8; break;      // C_CURSOR1PIC
				case 'M_SEL2': pic = 9; break;      // C_CURSOR2PIC
				case 'M_SELCT0': pic = 10; break;   // C_NOTSELECTEDPIC
				case 'M_SELCT1': pic = 11; break;   // C_SELECTEDPIC
				case 'M_CNTRLS': pic = 12; break;   // C_MOUSELBACKPIC
				case 'SKILL1': pic = 13; break;     // C_BABYMODEPIC..
				case 'SKILL2': pic = 14; break;
				case 'SKILL3': pic = 15; break;
				case 'SKILL4': pic = 16; break;
				case 'M_GCNTRLS': case 'OPTMNU_CONTROLS': pic = 20; break; // C_CONTROLPIC
				case 'M_CUSTOM': pic = 21; break;   // C_CUSTOMIZEPIC
				case 'M_LOADGM': pic = 22; break;
				case 'M_SAVEGM': pic = 23; break;
				case 'M_BACKDROP': pic = 17; break; // C_MENUBACKDROPPIC, behind every menu (ClearMScreen)
			}
			if (pic > 0)
			{
				TextureID tex = TexMan.CheckForTexture(String.Format("CTKV%04d", pic), usetype);
				if (tex.IsValid()) { return tex; }
			}
		}
		return Super.MenuTexture(game, name, usetype);
	}

	// The menu backdrop (ClearMScreen's BORDCOLOR), which the menus also fade through
	override int FadeColor(String game)
	{
		String ext = ActiveExt(game);
		if (ext == "COT") { return 0x00008A; }
		if (ext == "EIS") { return 0x000000; }
		if (ext == "HZL") { return 0x394D35; }
		if (ext == "CTK") { return 0x2C2C2C; }
		return 0x8A0000;
	}
	override int IntermissionColor(String game) { return ActiveExt(game) == "CTK" ? 0x142C1C : 0x004141; }

	// Per-game door & pushwall sounds (SndSeq.txt) without overriding global TC sounds.
	override int DoorSound(String game, PolyobjectHandle po, bool pushwall)
	{
		String ext = WsjTcGame.Family(game);
		if (ext == "CTO") { return pushwall ? 12 : 11; }
		if (ext == "HZL") { return pushwall ? 14 : 13; }
		if (ext == "COT") { return pushwall ? 16 : 15; }
		if (ext == "CTK") { return pushwall ? 18 : 17; }
		if (ext == "EIS") { return pushwall ? 20 : 19; }
		return -1;
	}

	// Map Wolf3D song names to WSJ's authentic extracted AUDIOT IMF tracks (COT/EIS/CTO/HZL).
	override String Music(String game, String song)
	{
		String ext = ActiveExt(game);
		if ((ext != "COT" && ext != "EIS" && ext != "CTO" && ext != "HZL") || !song.Length()) { return ""; }
		if (song.Left(6) ~== "Music/" || song.Left(6) ~== (ext .. "MUS")) { return ""; }

		static const String names[] = {
			"CORNER", "DUNGEON", "WARMARCH", "GETTHEM", "HEADACHE", "HITLWLTZ", "INTROCW3",
			"NAZI_NOR", "NAZI_OMI", "POW", "SALUTE", "SEARCHN", "SUSPENSE", "VICTORS",
			"WONDERIN", "FUNKYOU", "ENDLEVEL", "GOINGAFT", "PREGNANT", "ULTIMATE",
			"NAZI_RAP", "ZEROHOUR", "TWELFTH", "ROSTER", "URAHERO", "VICMARCH", "PACMAN"
		};
		String s = song.MakeUpper();
		if (s == "INTRO") { s = "NAZI_NOR"; }
		for (int i = 0; i < names.Size(); i++)
		{
			if (s == names[i]) { return String.Format("Music/%sMUS%02i.wlf", ext, i); }
		}
		return String.Format("Music/%sMUS14.wlf", ext);
	}

	// Each game's own menu colours, sampled from its DOS menus (DOSBox) or read from source
	// (TotenkopfSDL wl_menu.h): DrawWindow's fill (BKGDCOLOR), its outline above and left
	// (DEACTIVE, also the greyed-out entries) and below and right (BORD2COLOR)
	//   COT: Wolf3D's layout in blues   backdrop 0x00008a, fill 0x000059, 0x000071 / 0x0000d7
	//   EIS: black windows, grey edges  backdrop 0,        fill 0,        0x717171 / 0x717171
	//   HZL: greens                     backdrop 0x394d35, fill 0x182d18, 0x2d412d / 0x4d6149
	//   CTO: Wolf3D's own reds          backdrop 0x8a0000, fill 0x590000, 0x710000 / 0xd70000
	//   CTK: palette 0 fill, 0x1b (0x545454) / 0x1d (0x383838); its menus draw a backdrop
	//        picture (C_MENUBACKDROPPIC, 17), which the TC can't put behind Wolf3D-style
	//        menus, so BORDCOLOR 0x1e (0x2c2c2c) stands in for it
	override bool, Color, Color, Color WindowColors(String game)
	{
		if (g_sod < 0) { return false, 0, 0, 0; } // the game picker keeps the TC's own grey
		String ext = ActiveExt(game);
		if (ext == "COT") { return true, 0x000059, 0x000071, 0x0000D7; }
		if (ext == "EIS") { return true, 0x000000, 0x717171, 0x717171; }
		if (ext == "HZL") { return true, 0x182D18, 0x2D412D, 0x4D6149; }
		if (ext == "CTK") { return true, 0x000000, 0x545454, 0x383838; }
		return true, 0x590000, 0x710000, 0xD70000;
	}

	override int DisabledColor(String game)
	{
		if (g_sod < 0) { return -1; }
		String ext = ActiveExt(game);
		if (ext == "COT") { return Font.FindFontColor("WsjCotDisable"); }
		if (ext == "EIS") { return Font.FindFontColor("WsjEisDisable"); }
		if (ext == "HZL") { return Font.FindFontColor("WsjHzlDisable"); }
		if (ext == "CTK") { return Font.FindFontColor("WsjCtkDisable"); }
		return Font.FindFontColor("WsjCtoDisable");
	}

	// The play border, Get Psyched and the intermission: all four DOS games keep Wolf3D's
	// VIEWCOLOR 0x7f (0x004141, the TC's teal); TotenkopfSDL's VIEWCOLOR is 0x57 (0x142c1c)
	override bool DrawBackdrop(String game, int x, int y, int w, int h)
	{
		if (w <= 0 || h <= 0 || ActiveExt(game) != "CTK") { return false; }
		Menu cur = Menu.GetCurrentMenu(); // its menus show the backdrop picture (M_BACKDROP)
		if (cur && !(cur is "GetPsyched") && !(cur is "DeathCamMessage")) { return false; }
		Screen.Dim(0x142C1C, 1.0, x, y, w, h);
		return true;
	}

	// --- Maps & Flats -------------------------------------------------------

	// Remap plane-1 codes 1..8 before Wolf3D-TC scans for player starts (orb-tc 8d30124),
	// and stash CTK plane-2 per-tile textured floor/ceiling indices for WsjFlats.
	override void PrepareMap(ParsedMap pm)
	{
		if (WsjTcGame.Family(pm.extension) != "CTK") { return; }
		for (int i = 0; i < pm.planes[1].Size(); i++)
		{
			int c = pm.planes[1][i];
			if (c >= 1 && c <= 8) { pm.planes[1][i] = 0x1000 + c - 1; }
		}
		// The four corners hold CTK's level settings; SetupGameLevel reads them and puts
		// the neighbouring wall there
		int w = pm.width, h = pm.height;
		int tl = pm.planes[0][0], tr = pm.planes[0][w - 1], bl = pm.planes[0][(h - 1) * w], br = pm.planes[0][h * w - 1];
		pm.planes[0][0] = pm.planes[0][1];
		pm.planes[0][w - 1] = pm.planes[0][w + w - 1];
		pm.planes[0][h * w - 1] = pm.planes[0][h * w - 2];
		pm.planes[0][(h - 1) * w] = pm.planes[0][(h - 2) * w];
		if (pm.planes.Size() > 2)
		{
			let fd = new("WsjFlatData");
			fd.ext = "CTK";
			fd.shade = tl;
			fd.features = tr;
			fd.bottomleft = bl;
			fd.music = br;
			fd.ambdefault = pm.planes[1][h * w - 1];
			for (int i = 0; i < pm.planes[2].Size(); i++)
			{
				fd.flats.Push(pm.planes[2][i]);
				pm.planes[2][i] = 0;
			}
			pm.extdata = fd;
		}
	}

	override int, int, String, String, bool LevelFlats(String game, ParsedMap map)
	{
		String ext = WsjTcGame.Family(game);
		if (!ext.Length()) { return -1, -1, "", "", false; }

		int base = WsjTcGame.MapBase(ext);
		int slot = clamp(map.mapnum - base - 1, 0, 20);

		if (ext == "COT")
		{
			// CSTORM.EXE vgaCeiling[] (DS:0x13EE, read by VGAClearScreen at the map number).
			// Maps 1 and 18 draw the star sky instead (the DS:0x13C6 table), so 0 there.
			static const int cotCeil[] = {
				0x00, 0x00, 0x7E, 0x1D, 0x1D, 0x1D, 0x1D, 0x4E, 0x1F, 0x00,
				0x00, 0x1D, 0x1D, 0xBF, 0xDC, 0x1F, 0x1D, 0x00, 0x00
			};
			return cotCeil[clamp(slot, 0, cotCeil.Size() - 1)], 0x19, "", "", false;
		}
		if (ext == "EIS")
		{
			// WOLF3D.EXE _vgaCeiling[] and VGAClearScreen's floor: snow (0x10) when
			// gamestate.mapon (0-9 within each of EIS's two episodes) is 0-2, so levels 1-3 and
			// 11-13; its checks for mapon 10 and 18 never match. Grey elsewhere.
			static const int eisCeil[] = { 0x71, 0x71, 0x71, 0x1D, 0x1D, 0x1D, 0x00, 0x1D, 0x1D, 0x1D, 0x2D, 0x1D, 0x1D, 0x10, 0x1D, 0x1D, 0x00, 0x1D, 0x71, 0x1D };
			static const int eisFloor[] = { 0x10, 0x10, 0x10, 0x19, 0x19, 0x19, 0x19, 0x19, 0x19, 0x19, 0x10, 0x10, 0x10, 0x19, 0x19, 0x19, 0x19, 0x19, 0x19, 0x19 };
			int e = clamp(slot, 0, 19);
			return eisCeil[e], eisFloor[e], "", "", false;
		}
		if (ext == "CTO")
		{
			// Exact vgaCeiling[] extracted from totenkopfv12.zip WOLF3D.EXE @ 0x3c1f6.
			static const int ctoCeil[] = {
				0x1F, 0x1D, 0x1F, 0x00, 0x00, 0x1D, 0x1D, 0x11, 0xBF, 0x1D,
				0x4E, 0x1D, 0x2D, 0x1D, 0x1F, 0x1D, 0xDD, 0x1D, 0x1F, 0x11, 0xBF
			};
			return ctoCeil[clamp(slot, 0, ctoCeil.Size() - 1)], 0x19, "", "", false;
		}
		if (ext == "HZL")
		{
			// HZAHLUNG.EXE vgaCeiling[] (TD symbol), indexed by the absolute map: black or 0x1D
			static const int hzlCeil[] = { 0x00, 0x00, 0x00, 0x00, 0x1D, 0x00, 0x00, 0x1D, 0x1D, 0x00, 0x00, 0x1D, 0x1D, 0x00, 0x1D, 0x00, 0x1D, 0x00, 0x1D, 0x00, 0x00, 0x00 };
			return hzlCeil[clamp(slot, 0, hzlCeil.Size() - 1)], 0x19, "", "", false;
		}
		// CTK: VGAClearScreen's colours from the bottom-left corner (floor low byte,
		// ceiling high byte; under a parallax sky the high byte is the sky's first page)
		let fd = WsjFlatData(map.extdata);
		if (fd)
		{
			int ceil = (fd.features & 0x02) ? 0 : fd.bottomleft >> 8;
			return ceil, fd.bottomleft & 0xFF, "", "", false;
		}
		return 0x00, 0x00, "", "", false;
	}

	// Supports "+wsj_tc_startmap EXT:slot" (e.g. "COT:0", "EIS:0", "CTK:0").
	override ParsedMap StartingMap(MapHandler handler)
	{
		CVar cv = CVar.FindCVar("wsj_tc_startmap");
		String target = cv ? cv.GetString() : "";
		if (!target.Length())
		{
			String ext = WsjTcGame.Family(g_modgame);
			if (!ext.Length()) { ext = "COT"; }
			int want = WsjTcGame.MapNumber(ext, 0);
			for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
			{
				ParsedMap pm = handler.parsedmaps.maps[m];
				if (pm.extension.MakeUpper() == ext && pm.mapnum == want) { return pm; }
			}
			return null;
		}

		Array<String> parts;
		target.Split(parts, ":");
		String ext = parts.Size() > 1 ? parts[0].MakeUpper() : ActiveExt("");
		int slot = parts.Size() > 1 ? parts[1].ToInt() : target.ToInt();
		int want = WsjTcGame.MapNumber(ext, slot);

		ParsedMap start;
		for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
		{
			ParsedMap pm = handler.parsedmaps.maps[m];
			if (pm.extension.MakeUpper() == ext && pm.mapnum == want) { start = pm; break; }
		}
		if (cv) { cv.SetString(""); }
		return start;
	}

	// The game's own status bar (VGAGRAPH 86-130, Wolf3D 1.4 layout; WolfModBase/StatusBar.zs)
	// for COT, EIS, CTO and HZL. CTK's SDL bar has a different picture layout (still the TC's).
	override bool DrawStatusBar(String game, ClassicStatusBar sb, int points, int lives)
	{
		ParsedMap pm = MapHandler.GetCurrentMap();
		if (!pm || !WsjTcGame.IsGame(pm.extension)) { return false; }
		String ext = pm.extension.MakeUpper();
		if (ext == "CTK") { return DrawCtkBar(sb, pm.mapnum - WsjTcGame.MapBase(ext) - 1, points, lives); }
		int slot = pm.mapnum - WsjTcGame.MapBase(ext) - 1;
		int armor = -1;
		if (ext == "HZL") // HZL's bar has an ARMOR box where the weapon picture goes
		{
			let arm = BasicArmor(sb.CPlayer.mo ? sb.CPlayer.mo.FindInventory("BasicArmor") : null);
			armor = arm ? arm.Amount : 0;
		}
		if (ext == "EIS")
		{
			// WOLF3D.EXE DrawWeapon: weapons 4-6 show pictures 135-137; DrawAmmo is 3 digits wide
			Weapon w = sb.CPlayer ? sb.CPlayer.ReadyWeapon : null;
			int wp = w is "EisFlamethrowerPickup" ? 135 : w is "EisRocketLauncherPickup" ? 136 : w is "EisBlitzPickup" ? 137 : -1;
			return WolfModStatusBar.Draw(sb, ext .. "V", slot % 10 + 1, points, lives, weaponpic: wp, ammowidth: 3);
		}
		return WolfModStatusBar.Draw(sb, ext .. "V", slot % 10 + 1, points, lives, armor: armor);
	}

	// Castle Totenkopf SDL's bar (TotenkopfSDL wl_agent.cpp, gfxv_wl6.h): STATUSBARPIC 67,
	// KEY0PIC 71 with KEY1-4PIC 72-75 over it, N_BLANKPIC 76, N_0PIC 77, FACE1APIC 87,
	// FACE8APIC 108. Floor (3,2), score (6,7), lives (15,1), health (21,3), ammo (26,3,
	// blank without ammo), armor (33,3), keys at column 30 rows 4/12/20/28.
	ui bool DrawCtkBar(ClassicStatusBar sb, int slot, int points, int lives)
	{
		PlayerInfo player = sb.CPlayer;
		if (!player || !player.mo) { return false; }
		Actor mo = player.mo;
		if (points < 0) { points = sb.GetAmount("Score"); }
		if (lives < 0) { lives = LifeHandler.GetLives(mo); if (!multiplayer && mo.health <= 0) { lives++; } }
		String p = "CTKV";
		sb.DrawImage("CTKV0067", (160, 200), StatusBarCore.DI_SCREEN_CENTER_BOTTOM | StatusBarCore.DI_ITEM_CENTER_BOTTOM);
		WolfModStatusBar.Number(sb, p, 3, 2, slot + 1, 76, 77); // DrawLevel: mapon+1
		WolfModStatusBar.Number(sb, p, 6, 7, points, 76, 77);
		WolfModStatusBar.Number(sb, p, 15, 1, lives, 76, 77);
		WolfModStatusBar.Number(sb, p, 21, 3, mo.health, 76, 77);
		Weapon w = player.ReadyWeapon;
		WolfModStatusBar.Number(sb, p, 26, 3, w && w.Ammo1 ? w.Ammo1.Amount : -1, 76, 77);
		WolfModStatusBar.Number(sb, p, 33, 3, mo.CountInv("CtkArmorPoints"), 76, 77);
		int face = mo.health <= 0 ? 108 : 87 + 3 * clamp((100 - mo.health) / 16, 0, 6) + (level.maptime / 70) % 3;
		WolfModStatusBar.Pic(sb, p, face, 136, 4);
		WolfModStatusBar.Pic(sb, p, 71, 240, 4);
		if (mo.FindInventory("YellowKey", true)) { WolfModStatusBar.Pic(sb, p, 72, 240, 4); }
		if (mo.FindInventory("BlueKey", true)) { WolfModStatusBar.Pic(sb, p, 73, 240, 12); }
		if (mo.FindInventory("RedKey", true)) { WolfModStatusBar.Pic(sb, p, 74, 240, 20); }
		if (mo.FindInventory("GreenKey", true)) { WolfModStatusBar.Pic(sb, p, 75, 240, 28); }
		return true;
	}


	// CTK's one-way doors (TotenkopfSDL wl_act1.cpp CheckLock): tiles 260/261 (dr_lock_fw)
	// won't open while the player's tile x or y is below the door's, 262/263 (dr_lock_bw)
	// while either is above it: "This door is locked from the other side".
	override bool AllowDoorUse(String game, Line ln, Actor activator)
	{
		if (!activator || !activator.player) { return true; }
		ParsedMap pm = WsjTcGame.CurrentMap();
		if (!pm || pm.extension.MakeUpper() != "CTK") { return true; }
		Vector2 door = ParsedMap.CoordsToGrid((ln.v1.p + ln.v2.p) / 2);
		int code = pm.TileAt(door);
		if (code < 260 || code > 263) { return true; }
		Vector2 at = ParsedMap.CoordsToGrid(activator.pos.xy);
		bool blocked = code <= 261 ? (at.x < door.x || at.y < door.y) : (at.x > door.x || at.y > door.y);
		if (!blocked) { return true; }
		activator.A_StartSound("*usefail", CHAN_VOICE); // NOWAYSND
		activator.A_Print("This door is locked from the other side");
		return false;
	}

}
