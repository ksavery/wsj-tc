// Castle Totenkopf SDL (WSJ / Wolf4SDL) custom statics, ambience, enemies & bosses.
// Ground truth from totenkopf/TotenkopfSDLSourceCode.zip (wl_act1.cpp, wl_act2.cpp,
// wl_game.cpp, wl_state.cpp, wl_play.cpp) and totenkopf/Wolf4SDL.exe.

class CtkSolidStatic : Actor { Default { Radius 24; Height 64; +SOLID; } }
class CtkDecorStatic : Actor { Default { +NOINTERACTION; } }

// Directional flat wall-sprites (FL_DIR_VERT_MID = angle 0, FL_DIR_HORIZ_MID = angle 90)
class CtkDirVertStatic : Actor
{
	Default { Radius 24; Height 64; +SOLID; +WALLSPRITE; }
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 0; }
}
class CtkDirHorizStatic : Actor
{
	Default { Radius 24; Height 64; +SOLID; +WALLSPRITE; }
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 90; }
}
class CtkDirVertDecor : Actor
{
	Default { +NOINTERACTION; +WALLSPRITE; }
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 0; }
}

// --- Custom Statics & Keys (_statinfo[48..84], tiles 71..89, 12..18, 225..227, 352..353, 366..368) ---

class CtkStove          : CtkDirVertDecor   { States { Spawn: VINE A -1; Stop; } }
class CtkOpTable1       : CtkSolidStatic    { States { Spawn: A017 V -1; Stop; } }
class CtkOpTable2       : CtkSolidStatic    { States { Spawn: A017 W -1; Stop; } }
class CtkOpTable3       : CtkSolidStatic    { States { Spawn: A017 X -1; Stop; } }
// Locks match keys by exact class or species, not parent class (uzdoom a_keys.cpp)
class CtkBronzeKey      : RedKey            { Default { Species "RedKey"; Inventory.PickupSound "ctk/getkey"; Inventory.PickupMessage "Bronze Key"; } States { Spawn: A017 Y -1; Stop; } }
class CtkElevatorKey    : GreenKey          { Default { Species "GreenKey"; Inventory.PickupSound "ctk/getkey"; Inventory.PickupMessage "Elevator Key"; } States { Spawn: A017 Z -1; Stop; } }
class CtkToxicBarrel    : CtkSolidStatic    { States { Spawn: A018 A -1; Stop; } }
class CtkDeadPrisoner   : CtkDecorStatic    { States { Spawn: A018 B -1; Stop; } }
class CtkBrains         : CtkDecorStatic    { States { Spawn: A018 C -1; Stop; } }
class CtkSeveredArm     : CtkDecorStatic    { States { Spawn: A018 D -1; Stop; } }
class CtkGibs2          : CtkDecorStatic    { States { Spawn: A018 E -1; Stop; } }
class CtkGibs3          : CtkDecorStatic    { States { Spawn: A018 F -1; Stop; } }
class CtkLabTable2      : CtkSolidStatic    { States { Spawn: A018 H -1; Stop; } }
class CtkSandbags1V     : CtkDirVertStatic  { States { Spawn: A018 T -1; Stop; } }
class CtkSandbags1H     : CtkDirHorizStatic { States { Spawn: A018 T -1; Stop; } }
class CtkSandbags2V     : CtkDirVertStatic  { States { Spawn: A018 U -1; Stop; } }
class CtkSandbags2H     : CtkDirHorizStatic { States { Spawn: A018 U -1; Stop; } }
class CtkConcreteWinV   : CtkDirVertStatic  { States { Spawn: A018 V -1; Stop; } }
class CtkConcreteWinH   : CtkDirHorizStatic { States { Spawn: A018 W -1; Stop; } }
class CtkCharredSkel    : CtkSolidStatic    { States { Spawn: A018 X -1; Stop; } }
class CtkSpecial352V    : CtkDirVertStatic  { States { Spawn: A018 Y -1; Stop; } }
class CtkSpecial353H    : CtkDirHorizStatic { States { Spawn: A018 Z -1; Stop; } }
class CtkSpecial366H    : CtkDirHorizStatic { States { Spawn: A019 G -1; Stop; } }
class CtkSpecial367H    : CtkDirHorizStatic { States { Spawn: A019 H -1; Stop; } }
class CtkSpecial368H    : CtkDirHorizStatic { States { Spawn: A019 I -1; Stop; } }

// Tile 225: Animated acid pool (bo_acid, SPR_STAT_53_1..2, hurts player on touch)
class CtkAcidPool : Actor
{
	// CheckEnemyBlock: acid keeps enemies out too
	Default { Radius 32; Height 64; +SOLID; +NOGRAVITY; }
	override bool CanCollideWith(Actor other, bool passive) { return other.bIsMonster; }
	// GetBonus bo_acid runs every frame the player stands on it (DrawScaleds), up to 70
	// a second: TakeDamage(1), or (2) on baby, which TakeDamage quarters to nothing
	override void Tick()
	{
		Super.Tick();
		if (skill <= 0) { return; }
		let p = players[consoleplayer].mo;
		if (!p || p.health <= 0) { return; }
		Vector2 a = ParsedMap.CoordsToGrid(p.pos.xy), b = ParsedMap.CoordsToGrid(pos.xy);
		if (int(a.x) != int(b.x) || int(a.y) != int(b.y)) { return; }
		p.DamageMobj(self, null, 2, 'Slime');
	}
	States { Spawn: AACD AB 6 Bright; Loop; }
}

// --- statinfo entries where CTK differs from stock (TotenkopfSDL wl_act1.cpp) ----------
// 67: light bulb (none, FL_FULLBRIGHT), not stock's hanging pots; 68: stove (block,
// FL_FULLBRIGHT, animframes 2: picnum +TimeCount/6 % 2, so 47/48 swap every 6/70 s)
class CtkLightBulb : CtkDecorStatic { States { Spawn: POT2 A -1 Bright; Stop; } }
class CtkGlowStove : CtkSolidStatic { States { Spawn: STOV A 3 Bright; SPEC A 3 Bright; Loop; } }
class CtkWindow : CtkSolidStatic { States { Spawn: BASK A -1; Stop; } } // 46: block, not none
class CtkBloodyBones : CtkDecorStatic { States { Spawn: HLTH B -1; Stop; } }   // 57: none, not bo_gibs
class CtkBloodPool : CtkDecorStatic { States { Spawn: HLTH A -1; Stop; } }  // 61: none, not bo_gibs

// --- Plane-1 markers (TotenkopfSDL wl_def.h, wl_state.cpp CheckEnemyBlock, wl_agent.cpp) --
// 101 ENEMYBLOCK: enemies never walk onto the tile; 103-106 KEY1-4ENEMYBLOCK: the same
// until the player has that key (gold, silver, bronze, elevator key)
class CtkEnemyBlock : Actor
{
	Default { Radius 32; Height 64; +SOLID; +NOGRAVITY; +NOSECTOR; +DONTSPLASH; }
	virtual Class<Inventory> KeyClass() { return null; }
	override bool CanCollideWith(Actor other, bool passive)
	{
		if (!other.bIsMonster) { return false; }
		Class<Inventory> k = KeyClass();
		if (!k) { return true; }
		let p = players[consoleplayer].mo;
		return !(p && p.FindInventory(k, true));
	}
	States { Spawn: TNT1 A -1; Stop; }
}
class CtkKey1EnemyBlock : CtkEnemyBlock { override Class<Inventory> KeyClass() { return "YellowKey"; } }
class CtkKey2EnemyBlock : CtkEnemyBlock { override Class<Inventory> KeyClass() { return "BlueKey"; } }
class CtkKey3EnemyBlock : CtkEnemyBlock { override Class<Inventory> KeyClass() { return "CtkBronzeKey"; } }
class CtkKey4EnemyBlock : CtkEnemyBlock { override Class<Inventory> KeyClass() { return "CtkElevatorKey"; } }

// 99 EXITTILE (VictoryTile), 100 ENDLEVELTILE (CheckExitType: the secret level when the
// floor there is ALTELEVATORTILE 107), 102 ALERTENEMYTILE (alerts the player's area)
class CtkPlayerTile : Actor
{
	Default { +NOINTERACTION; +NOBLOCKMAP; }
	bool PlayerHere()
	{
		let p = players[consoleplayer].mo;
		if (!p || p.health <= 0) { return false; }
		Vector2 a = ParsedMap.CoordsToGrid(p.pos.xy), b = ParsedMap.CoordsToGrid(pos.xy);
		return int(a.x) == int(b.x) && int(a.y) == int(b.y);
	}
	States { Spawn: TNT1 A -1; Stop; }
}
class CtkExitTile : CtkPlayerTile
{
	override void Tick() { Super.Tick(); if (PlayerHere()) { level.ExitLevel(0, false); Destroy(); } }
}
class CtkEndLevelTile : CtkPlayerTile
{
	override void Tick()
	{
		Super.Tick();
		if (!PlayerHere()) { return; }
		ParsedMap pm = WsjTcGame.CurrentMap();
		Vector2 g = ParsedMap.CoordsToGrid(pos.xy);
		int code = pm ? pm.planes[0][int(g.y) * pm.width + int(g.x)] : 0;
		if (code == 107) { level.SecretExitLevel(0); } else { level.ExitLevel(0, false); }
		Destroy();
	}
}
class CtkAlertTile : CtkPlayerTile
{
	override void Tick()
	{
		Super.Tick();
		if (!PlayerHere() || level.maptime % 4) { return; }
		let p = players[consoleplayer].mo;
		MapHandler.ActivateFloorCode(p.pos.xy, p);
	}
}

// Tile 226: Animated solid lab prop (SPR_STAT_52_1..2)
class CtkLabMachine : CtkSolidStatic
{
	States { Spawn: AS52 AB 6 Bright; Loop; }
}

// Tile 227: Electrode hazard (SpawnDeadGuard -> s_electro1..8, SPR_STAT_54_1..2, AMBELECTRO.ogg)
class CtkElectrode : CtkSolidStatic
{
	States
	{
		Spawn:
			AELC A 2 Bright;
			AELC B 2 Bright;
			AELC A 2 Bright;
			AELC B 2 Bright;
			AELC A 0 A_Jump(32, "Zap");
			Loop;
		Zap:
			AELC A 2 Bright A_StartSound("ctk/ambelectro", CHAN_AUTO, CHANF_DEFAULT, 0.55);
			AELC B 2 Bright;
			Goto Spawn;
	}
}

// Placed Enemy Corpses (tiles 125, 344..351, ScanInfoPlane SpawnSimpleStatic)
class CtkDeadSniper    : CtkDecorStatic { States { Spawn: ASNP F -1; Stop; } }
class CtkDeadDog       : CtkDecorStatic { States { Spawn: WDOG K -1; Stop; } }
class CtkDeadSS        : CtkDecorStatic { States { Spawn: WBLU N -1; Stop; } }
class CtkDeadOfficer   : CtkDecorStatic { States { Spawn: WWHT O -1; Stop; } }
class CtkDeadMutant    : CtkDecorStatic { States { Spawn: WMUT O -1; Stop; } }
class CtkDeadScientist : CtkDecorStatic { States { Spawn: ASCI N -1; Stop; } }
class CtkDeadSSOfficer : CtkDecorStatic { States { Spawn: ASOF N -1; Stop; } }
class CtkDeadWaffenSS  : CtkDecorStatic { States { Spawn: AWAF N -1; Stop; } }
class CtkDeadWaffenOfc : CtkDecorStatic { States { Spawn: AWFO N -1; Stop; } }

// --- Ambience (TotenkopfSDL wl_play.cpp DoAmbience; ScanInfoPlane 600-611) -------------
// Each floor area has an ambience: tile 600 silences the area it stands in, 601-611 set
// hall, prison 1/2, machine 1/2, restroom, dripping, screams, battle, execution 1/2; the
// rest use the default from the plane-1 corner tile (63,63). The player's area plays its
// ambience: one of a set every 20 s (hall), 12 s (prison, battle) or 15 s (screams), a
// loop (machines, restroom, dripping), or one shot that then silences the area
// (executions).
class CtkAmbBase : Actor
{
	Default { +NOINTERACTION; +NOBLOCKMAP; +NOGRAVITY; }
	virtual int AmbType() { return -1; }
	override void PostBeginPlay()
	{
		Super.PostBeginPlay();
		let h = CtkAmbience(EventHandler.Find("CtkAmbience"));
		if (h) { h.SetArea(pos.xy, AmbType()); }
		Destroy();
	}
	States { Spawn: TNT1 A -1; Stop; }
}
class CtkAmbNone : CtkAmbBase { override int AmbType() { return -1; } }
class CtkAmbHall : CtkAmbBase { override int AmbType() { return 1; } }
class CtkAmbPrison1 : CtkAmbBase { override int AmbType() { return 2; } }
class CtkAmbPrison2 : CtkAmbBase { override int AmbType() { return 3; } }
class CtkAmbMachine1 : CtkAmbBase { override int AmbType() { return 4; } }
class CtkAmbMachine2 : CtkAmbBase { override int AmbType() { return 5; } }
class CtkAmbRestroom : CtkAmbBase { override int AmbType() { return 6; } }
class CtkAmbDripping : CtkAmbBase { override int AmbType() { return 7; } }
class CtkAmbScreams : CtkAmbBase { override int AmbType() { return 8; } }
class CtkAmbBattle : CtkAmbBase { override int AmbType() { return 9; } }
class CtkAmbExec1 : CtkAmbBase { override int AmbType() { return 10; } }
class CtkAmbExec2 : CtkAmbBase { override int AmbType() { return 11; } }

class CtkAmbience : EventHandler
{
	Array<int> area; // per floor area: -1 none, 0 default, 1-11
	int defaultamb, count, last;
	bool looped;
	Actor emitter;

	static int AreaAt(Vector2 at)
	{
		ParsedMap pm = WsjTcGame.CurrentMap();
		if (!pm) { return -1; }
		Vector2 g = ParsedMap.CoordsToGrid(at);
		int gx = int(g.x), gy = int(g.y);
		if (gx < 0 || gy < 0 || gx >= pm.width || gy >= pm.height) { return -1; }
		int code = pm.planes[0][gy * pm.width + gx];
		return (code >= 107 && code < 107 + 37) ? code - 107 : -1;
	}

	void SetArea(Vector2 at, int amb)
	{
		int a = AreaAt(at);
		if (a < 0) { return; }
		while (area.Size() <= a) { area.Push(0); }
		area[a] = amb;
	}

	override void WorldLoaded(WorldEvent e)
	{
		area.Clear();
		count = 0; last = -2; looped = false;
		ParsedMap pm = WsjTcGame.CurrentMap();
		let fd = pm ? WsjFlatData(pm.extdata) : null;
		defaultamb = (fd && fd.ambdefault > 600) ? fd.ambdefault - 600 : 0;
	}

	void PlayAmb(Sound s, bool loop = false)
	{
		let p = players[consoleplayer].mo;
		if (!p) { return; }
		if (loop) { p.A_StartSound(s, CHAN_7, CHANF_LOOPING | CHANF_UI, 0.6, ATTN_NONE); }
		else { p.A_StartSound(s, CHAN_6, CHANF_UI, 0.6, ATTN_NONE); }
	}

	override void WorldTick()
	{
		if (!WsjTcGame.Playing() || WsjTcGame.CurrentFamily() != "CTK") { return; }
		let p = players[consoleplayer].mo;
		if (!p || p.health <= 0) { return; }
		int a = AreaAt(p.pos.xy);
		int cur = (a >= 0 && a < area.Size()) ? area[a] : 0;
		if (cur == 0 && defaultamb > 0) { cur = defaultamb; }
		if (cur != last)
		{
			count = 0;
			if (looped) { p.A_StopSound(CHAN_7); looped = false; }
		}
		last = cur;
		if (looped) { return; }
		static const Sound hall[] = { "ctk/ambfootsteps", "ctk/ambdoor1", "ctk/ambdoor2" };
		static const Sound prison[] = { "ctk/ambchains1", "ctk/ambchains2", "ctk/ambcough1", "ctk/ambcough2", "ctk/ambtorture1", "ctk/ambtorture2", "ctk/ambtorture3", "ctk/ambtorture4", "ctk/ambtorture5" };
		static const Sound gunfire[] = { "ctk/ambgunfire1", "ctk/ambgunfire2", "ctk/ambgunfire3", "ctk/ambgunfire4", "ctk/ambgunfire5", "ctk/ambgunfire6", "ctk/ambgunfire7", "ctk/ambgunfire8" };
		switch (cur)
		{
			case 1: if (++count > 20 * 35) { count = 0; PlayAmb(hall[random(0, 2)]); } break;
			case 2: case 3: if (++count > 12 * 35) { count = 0; PlayAmb(prison[random(0, cur == 3 ? 3 : 8)]); } break;
			case 4: PlayAmb("ctk/ambmachine1", true); looped = true; break;
			case 5: PlayAmb("ctk/ambmachine2", true); looped = true; break;
			case 6: PlayAmb("ctk/ambrestroom", true); looped = true; break;
			case 7: PlayAmb("ctk/ambdripping", true); looped = true; break;
			case 8: if (++count > 15 * 35) { count = 0; PlayAmb(prison[random(4, 8)]); } break;
			case 9: if (++count > 12 * 35) { count = 0; PlayAmb(gunfire[random(0, 7)]); } break;
			case 10: case 11:
				PlayAmb(cur == 10 ? "ctk/ambgunfire6" : "ctk/ambgunfire8");
				if (a >= 0 && a < area.Size()) { area[a] = -1; }
				break;
		}
	}
}

// --- Standard & Variant Human Soldiers (wl_act2.cpp starthitpoints & KillActor drops) ---

class CtkGuard : Guard
{
	Default
	{
		ClassicBase.SkillHealth 25, 35, 50, 75;
		ClassicBase.ScoreAmount 100;
		Speed 4;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkpistol";
		DeathSound "ctk/grddeath";
		DropItem "CtkPistolDrop";
	}
}

class CtkGuard2 : CtkGuard { Default { ClassicBase.BaseSprite "AGR2"; } }

class CtkRifleman : Guard
{
	Default
	{
		ClassicBase.BaseSprite "ARIF";
		ClassicBase.SkillHealth 25, 35, 50, 75;
		ClassicBase.ScoreAmount 150;
		Speed 4;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkkar98";
		DeathSound "ctk/grddeath";
		DropItem "CtkKar98kDrop";
	}
}

class CtkInfantry : Guard
{
	Default
	{
		ClassicBase.BaseSprite "AINF";
		ClassicBase.SkillHealth 25, 35, 50, 75;
		ClassicBase.ScoreAmount 200;
		Speed 4;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkmp40";
		DeathSound "ctk/grddeath";
		DropItem "CtkMP40Drop";
	}
}

class CtkInfantry2 : CtkInfantry { Default { ClassicBase.BaseSprite "AIN2"; } }

// ScanInfoPlane guard spawner: 1/6 Guard, 1/6 Guard2, 2/6 Rifleman, 1/6 Infantry, 1/6 Infantry2
class CtkGuardRandom : RandomSpawner
{
	Default
	{
		DropItem "CtkGuard", 255, 1;
		DropItem "CtkGuard2", 255, 1;
		DropItem "CtkRifleman", 255, 2;
		DropItem "CtkInfantry", 255, 1;
		DropItem "CtkInfantry2", 255, 1;
	}
}

class CtkOfficer : Officer
{
	Default
	{
		ClassicBase.SkillHealth 25, 35, 50, 75;
		ClassicBase.ScoreAmount 400;
		Speed 5;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkpistol";
		DeathSound "ctk/grddeath";
		DropItem "CtkPistolDrop";
	}
}

class CtkOfficer2 : Guard
{
	Default
	{
		ClassicBase.BaseSprite "AOF2";
		ClassicBase.SkillHealth 25, 35, 50, 75;
		ClassicBase.ScoreAmount 400;
		Speed 5;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkmp40";
		DeathSound "ctk/grddeath";
		DropItem "CtkMP40Drop";
	}
}

class CtkOfficerRandom : RandomSpawner
{
	Default
	{
		DropItem "CtkOfficer", 255, 2;
		DropItem "CtkOfficer2", 255, 1;
	}
}

class CtkSS : SS
{
	Default
	{
		ClassicBase.SkillHealth 75, 100, 125, 150;
		ClassicBase.ScoreAmount 500;
		Speed 4;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkmp40";
		DeathSound "ctk/grddeath";
		DropItem "CtkMP40Drop";
	}
}

class CtkSS2 : CtkSS { Default { ClassicBase.BaseSprite "ASS2"; } }

class CtkSSRifleman : Guard
{
	Default
	{
		ClassicBase.BaseSprite "ASSR";
		ClassicBase.SkillHealth 75, 100, 125, 150;
		ClassicBase.ScoreAmount 500;
		Speed 4;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkkar98";
		DeathSound "ctk/grddeath";
		DropItem "CtkKar98kDrop";
	}
}

class CtkSSRandom : RandomSpawner
{
	Default
	{
		DropItem "CtkSS", 255, 1;
		DropItem "CtkSS2", 255, 1;
		DropItem "CtkSSRifleman", 255, 1;
	}
}

// Tiles 324..328: SS Officer / SS Officer 2 (75..150 HP, speed 5)
class CtkSSOfficer : SS
{
	Default
	{
		ClassicBase.BaseSprite "ASOF";
		ClassicBase.SkillHealth 75, 100, 125, 150;
		ClassicBase.ScoreAmount 600;
		Speed 5;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkmp40";
		DeathSound "ctk/grddeath";
		DropItem "CtkMP40Drop";
	}
}

class CtkSSOfficer2 : Guard
{
	Default
	{
		ClassicBase.BaseSprite "ASO2";
		ClassicBase.SkillHealth 75, 100, 125, 150;
		ClassicBase.ScoreAmount 600;
		Speed 5;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkpistol";
		DeathSound "ctk/grddeath";
		DropItem "CtkPistol";
	}
}

class CtkSSOfficerRandom : RandomSpawner
{
	Default
	{
		DropItem "CtkSSOfficer", 255, 1;
		DropItem "CtkSSOfficer2", 255, 1;
	}
}

// Tiles 329..333: Waffen-SS (150..250 HP, speed 4, STG44)
class CtkWaffenSS : SS
{
	Default
	{
		ClassicBase.BaseSprite "AWAF";
		ClassicBase.SkillHealth 150, 175, 200, 250;
		ClassicBase.ScoreAmount 800;
		Speed 4;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkstg44";
		DeathSound "ctk/grddeath";
		DropItem "CtkSTG44Drop";
	}
}

class CtkWaffenSS2 : CtkWaffenSS { Default { ClassicBase.BaseSprite "AWA2"; } }

class CtkWaffenSSRandom : RandomSpawner
{
	Default
	{
		DropItem "CtkWaffenSS", 255, 1;
		DropItem "CtkWaffenSS2", 255, 1;
	}
}

// Tiles 354..358: Gas-Mask Waffen-SS (150..250 HP, speed 4, STG44)
class CtkWaffenGas : CtkWaffenSS
{
	Default { ClassicBase.BaseSprite "AWFG"; }
}

// Tiles 334..338: Waffen-SS Officer (150..250 HP, speed 5, STG44)
class CtkWaffenOfficer : CtkWaffenSS
{
	Default
	{
		ClassicBase.BaseSprite "AWFO";
		Speed 5;
		ClassicBase.ScoreAmount 1000;
	}
}

// Tiles 339..343: Scientist (15..55 HP, speed 5, Pistol)
class CtkScientist : Guard
{
	Default
	{
		ClassicBase.BaseSprite "ASCI";
		ClassicBase.SkillHealth 15, 25, 40, 55;
		ClassicBase.ScoreAmount 100;
		Speed 5;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkpistol";
		DeathSound "ctk/grddeath";
		DropItem "CtkPistolDrop";
	}
}

class CtkScientist2 : CtkScientist { Default { ClassicBase.BaseSprite "ASC2"; } }

class CtkScientistRandom : RandomSpawner
{
	Default
	{
		DropItem "CtkScientist", 255, 1;
		DropItem "CtkScientist2", 255, 1;
	}
}

// --- Stationary Gunners (tiles 224 Sniper, 228..230 MG42 Nests) ---

// Tile 224: Stationary Sniper (75..150 HP, Kar98k, drops Scoped Kar98k)
class CtkSniper : ClassicNazi
{
	Default
	{
		ClassicBase.BaseSprite "ASNP";
		ClassicBase.SkillHealth 75, 100, 125, 150;
		ClassicBase.ScoreAmount 600;
		Speed 0;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkkar98";
		DeathSound "ctk/heavydeath";
		DropItem "CtkSniperRifle";
		+AMBUSH;
		+LOOKALLAROUND;
		+ClassicBase.OptionalRotations;
	}
	States
	{
		Spawn:
			ASNP G 0;
		Spawn.Stand:
			ASNP G 5 { if (!bDormant && !bDeafandBlind && GetAge() >= 2 && !GameHandler.CheckFizzle()) { A_Look(); } }
			Loop;
		Chase:
			ASNP G 10 A_FaceTarget();
			ASNP G 0 A_JumpIfTargetInLOS("Missile");
			Loop;
		Missile:
			ASNP G 15 A_FaceTarget();
			ASNP H 10 A_FaceTarget();
			ASNP I 5 Bright A_NaziShoot();
			ASNP H 15 A_StartSound("ctk/kar98bolt", CHAN_WEAPON);
			Goto Chase;
		Pain:
			ASNP A 4;
			Goto Chase;
		Death:
			ASNP B 0 A_DeathDrop();
			ASNP B 6 A_Scream();
			ASNP CD 6;
			ASNP F -1;
			Stop;
	}
}

// Tiles 228..230: Stationary MG42 Gunners (Guard 25..75, SS 75..150, Waffen 150..250 HP)
class CtkMG42Guard : ClassicNazi
{
	Default
	{
		ClassicBase.BaseSprite "AMGG";
		ClassicBase.SkillHealth 25, 35, 50, 75;
		ClassicBase.ScoreAmount 500;
		Speed 0;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkmg42";
		DeathSound "ctk/grddeath";
		DropItem "CtkMountedMG42Pickup";
		+AMBUSH;
		+LOOKALLAROUND;
		+ClassicBase.OptionalRotations;
	}
	States
	{
		Spawn:
			"####" G 0;
		Spawn.Stand:
			"####" G 5 { if (!bDormant && !bDeafandBlind && GetAge() >= 2 && !GameHandler.CheckFizzle()) { A_Look(); } }
			Loop;
		Chase:
			"####" G 6 A_FaceTarget();
			"####" G 0 A_JumpIfTargetInLOS("Missile");
			Loop;
		Missile:
			"####" G 10 A_FaceTarget();
			"####" H 3 Bright A_NaziShoot();
			"####" I 3 Bright A_NaziShoot();
			"####" H 3 Bright A_NaziShoot();
			"####" I 3 Bright A_NaziShoot();
			"####" H 3 Bright A_NaziShoot();
			"####" I 3 Bright A_NaziShoot();
			Goto Chase;
		Pain:
			"####" A 4;
			Goto Chase;
		Death:
			"####" B 0 A_DeathDrop();
			"####" B 6 A_Scream();
			"####" CD 6;
			"####" F -1;
			Stop;
	}
}

class CtkMG42SS : CtkMG42Guard
{
	Default
	{
		ClassicBase.BaseSprite "AMGS";
		ClassicBase.SkillHealth 75, 100, 125, 150;
		ClassicBase.ScoreAmount 700;
	}
}

class CtkMG42Waffen : CtkMG42Guard
{
	Default
	{
		ClassicBase.BaseSprite "AMGW";
		ClassicBase.SkillHealth 150, 175, 200, 250;
		ClassicBase.ScoreAmount 900;
	}
}

// --- Mech-Trooper (tile 359, AMST, 200/300/400/500 HP, MG42 rapid fire, drops CtkMG42Drop) ---

class CtkMechTrooper : ClassicBoss
{
	Default
	{
		ClassicBase.BaseSprite "AMST";
		ClassicBase.SkillHealth 200, 300, 400, 500;
		ClassicBase.ScoreAmount 2000;
		Speed 3;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkmg42";
		DeathSound "ctk/mechdeath";
		DropItem "CtkMG42Drop";
		+AMBUSH;
	}
	States
	{
		Spawn:
			AMST A 0;
		Spawn.Stand:
			AMST A 5 { if (!bDormant && !bDeafandBlind && GetAge() >= 2 && !GameHandler.CheckFizzle()) { A_Look(); } }
			Loop;
		Chase:
			AMST BBBBB 1 A_NaziChase();
			AMST BB 1;
			AMST CCCC 1 A_NaziChase();
			AMST DDDDD 1 A_NaziChase();
			AMST DD 1;
			AMST EEEE 1 A_NaziChase();
			Loop;
		Missile:
			AMST K 15 A_FaceTarget();
			AMST L 3 Bright A_NaziShoot();
			AMST M 3 Bright A_NaziShoot();
			AMST L 3 Bright A_NaziShoot();
			AMST M 3 Bright A_NaziShoot();
			AMST L 3 Bright A_NaziShoot();
			AMST M 3 Bright A_NaziShoot();
			Goto Chase;
		Death:
			AMST F 0 A_DeathDrop();
			AMST F 5 A_Scream();
			AMST GHI 5;
			AMST J -1;
			Stop;
	}
}

// --- Panzer Boss (tile 250, APNZ, 2000/3000/4000/5000 HP, rockets + chaingun, drops BlueKey) ---

class CtkPanzer : ClassicBoss
{
	Default
	{
		ClassicBase.BaseSprite "APNZ";
		ClassicBase.SkillHealth 2000, 3000, 4000, 5000;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "ctk/boss4sight";
		AttackSound "ctk/atkchaingun";
		DeathSound "ctk/boss4death";
		DropItem "BlueKey";
		+AMBUSH;
	}
	States
	{
		Spawn:
			APNZ B 0;
		Spawn.Stand:
			APNZ B 5 { if (!bDormant && !bDeafandBlind && GetAge() >= 2 && !GameHandler.CheckFizzle()) { A_Look(); } }
			Loop;
		Chase:
			APNZ BBBBB 1 A_NaziChase();
			APNZ BB 1;
			APNZ CCCC 1 A_NaziChase();
			APNZ DDDDD 1 A_NaziChase();
			APNZ DD 1;
			APNZ EEEE 1 A_NaziChase();
			Loop;
		Missile:
			APNZ F 10 A_FaceTarget();
			APNZ A 10 Bright { A_StartSound("ctk/missilefire", CHAN_WEAPON); A_SpawnProjectile("WolfRocket", 32, 0, 0); }
			APNZ G 5 Bright A_NaziShoot();
			APNZ H 5 Bright A_NaziShoot();
			APNZ G 5 Bright A_NaziShoot();
			APNZ H 5 Bright A_NaziShoot();
			Goto Chase;
		Death:
			APNZ B 0 A_DeathDrop();
			APNZ B 40 A_Scream();
			APNZ JKL 8;
			APNZ I 1 A_WolfBossDeath();
			APNZ I -1;
			Stop;
	}
}

// --- Per-game Dog, Mutant & Boss Subclasses (exact CTK starthitpoints, drops & ctk/* sounds) ---

class CtkDog : Dog
{
	Default
	{
		ClassicBase.SkillHealth 1, 1, 1, 1;
		SeeSound "ctk/dogbark";
		AttackSound "ctk/dogattack";
		DeathSound "ctk/dogdeath";
	}
}

class CtkMutant : Mutant
{
	Default
	{
		ClassicBase.SkillHealth 100, 125, 150, 175;
		AttackSound "ctk/mutantfire";
		DeathSound "ctk/mutantdeath";
		DropItem "CtkMP40";
	}
}

class CtkHans : HansGrosse
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "ctk/boss1sight";
		AttackSound "ctk/atkchaingun";
		DeathSound "ctk/boss1death";
		DropItem "YellowKey";
	}
}

class CtkSchabbs : DrSchabbs
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1550, 2400;
		SeeSound "ctk/boss2sight";
		AttackSound "ctk/mutantfire";
		DeathSound "ctk/boss2death";
		DropItem "YellowKey";
	}

	// CTK KillActor drops this; the TC's version of this boss ends the game in Wolf3D,
	// so its death never calls A_DeathDrop (with a drop item the level goes on)
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class CtkFake : FakeHitler
{
	Default
	{
		ClassicBase.SkillHealth 200, 300, 400, 500;
		ClassicBase.ScoreAmount 2000;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/flamethrower";
		DeathSound "ctk/heavydeath";
		DropItem "CtkFlamethrowerDrop";
	}
}

class CtkGretel : GretelGrosse
{
	Default
	{
		ClassicBase.SkillHealth 200, 300, 400, 500;
		ClassicBase.ScoreAmount 2000;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/atkchaingun";
		DeathSound "ctk/heavydeath";
		DropItem "CtkChaingunDrop";
	}
}

class CtkGift : Giftmacher
{
	Default
	{
		ClassicBase.SkillHealth 200, 300, 400, 500;
		ClassicBase.ScoreAmount 2000;
		SeeSound "ctk/grdsight";
		AttackSound "ctk/missilefire";
		DeathSound "ctk/heavydeath";
		DropItem "CtkPanzerschreckDrop";
	}

	// CTK KillActor drops this; the TC's version of this boss ends the game in Wolf3D,
	// so its death never calls A_DeathDrop (with a drop item the level goes on)
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class CtkFat : Fettgesicht
{
	Default
	{
		ClassicBase.SkillHealth 1450, 1550, 1650, 2000;
		ClassicBase.ScoreAmount 5000;
		SeeSound "ctk/boss3sight";
		AttackSound "ctk/atkchaingun";
		DeathSound "ctk/boss3death";
		DropItem "CtkBronzeKey";
	}

	// CTK KillActor drops this; the TC's version of this boss ends the game in Wolf3D,
	// so its death never calls A_DeathDrop (with a drop item the level goes on)
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class CtkHitler : Hitler
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "ctk/roar1";
		AttackSound "ctk/atkchaingun";
		DeathSound "ctk/roar2";
	}
}

class CtkHitlerMech : HitlerMech
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "ctk/roar1";
		AttackSound "ctk/atkchaingun";
		DeathSound "ctk/roar2";
	}
	States
	{
		Death:
			"####" H 5 A_Scream();
			"####" IJ 5;
			"####" K 0 A_SpawnItemEx("CtkHitler");
			"####" K 1 A_WolfBossDeath();
			"####" K -1;
			Stop;
	}
}

// Lock 64 (LockDefs.txt): the Totenkopf door's key, never placed in a map
class CtkTotenkopfSeal : Key {}

// The enemies' base sprites (ClassicBase.BaseSprite) are looked up by name, which the engine
// only knows once a state uses it (as the TC's own ClassicBase SpriteList); without this the
// Rifleman, Infantry, second Officer, second SS, SS Rifleman and second SS Officer had no sprite
class CtkSpriteList : Actor
{
	States
	{
		SpriteList:
			AGR2 A 0;
			AIN2 A 0;
			AINF A 0;
			AMGG A 0;
			AMGS A 0;
			AMGW A 0;
			AMST A 0;
			AOF2 A 0;
			APNZ A 0;
			ARIF A 0;
			ASC2 A 0;
			ASCI A 0;
			ASNP A 0;
			ASO2 A 0;
			ASOF A 0;
			ASS2 A 0;
			ASSR A 0;
			AWA2 A 0;
			AWAF A 0;
			AWFG A 0;
			AWFO A 0;
		Stop;
	}
}
