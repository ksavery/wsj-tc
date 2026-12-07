// Project: Eisenritter (Wolf Skevos-Jones, 2003) custom actors, pickups, keys, corpses, and enemies.
// Reverse-engineered from prjeisen.zip WOLF3D.EXE Borland TD 3.10 symbols:
// _ScanInfoPlane (tiles 19..338), _statinfo (tiles 23..86), _starthitpoints (27 classes),
// _FirstSighting, _KillActor, _A_DeathScream, _T_Shoot, _GetBonus, _InitDigiMap.

class EisSolidStatic : Actor { Default { Radius 24; Height 64; +SOLID; } }
class EisDecorStatic : Actor { Default { +NOINTERACTION; } }

// --- Keys (tiles 79 & 80; Species matches Wolf3D-TC Locks 3 & 4) ------------

class EisBronzeKey : RedKey
{
	Default
	{
		Species "RedKey";
		Radius 20;
		Height 64;
		Inventory.PickupMessage "Picked up the Bronze Key.";
		Inventory.PickupSound "eis/getkey";
	}
	States { Spawn: EST1 H -1; Stop; }
}

class EisIronKey : GreenKey
{
	Default
	{
		Species "GreenKey";
		Radius 20;
		Height 64;
		Inventory.PickupMessage "Picked up the Iron Key.";
		Inventory.PickupSound "eis/getkey";
	}
	States { Spawn: EST1 I -1; Stop; }
}

// --- Pickups & Extra Statics (statinfo[49..63], tiles 72..86) ----------------

// Tile 72 (pic 453, bo_25clip): +25 bullets up to 300 (WOLF3D.EXE _GetBonus case 24)
class EisClipBox : WolfClip
{
	Default { Inventory.Amount 25; Inventory.PickupSound "eis/getammo"; }
	States { Spawn: EST1 A -1; Stop; }
}

// Tiles 73..78 (pics 454..459): Flamethrower/Fuel, Panzerfaust/Rocket, Blitzgewehr/Cells.
// WOLF3D.EXE (TD symbols): weapons 4-6 in attackinfo[] (fire on frame 2; the flamethrower
// and Blitzgewehr fire again while held, action 3), own ammo with GiveFuel (max 50),
// GiveMissile (max 10), GiveCell (max 150); GetBonus gives 10 fuel, 1 missile, 20 cells;
// GiveWeapon gives 10 fuel, 2 missiles, 50 cells with the gun. GunAttack fires the gun's
// projectile (N_fire1 / S_SRocket / R_bolt1) and then the normal bullet as well.
class EisFuel : Ammo
{
	Default { Inventory.Amount 10; Inventory.MaxAmount 50; Ammo.BackpackAmount 0; Ammo.BackpackMaxAmount 50; Inventory.PickupSound "eis/getammo"; Inventory.PickupMessage ""; +INVENTORY.IGNORESKILL }
	States { Spawn: EST1 C -1; Stop; }
}
class EisMissiles : Ammo
{
	Default { Inventory.Amount 1; Inventory.MaxAmount 10; Ammo.BackpackAmount 0; Ammo.BackpackMaxAmount 10; Inventory.PickupSound "eis/getammo"; Inventory.PickupMessage ""; +INVENTORY.IGNORESKILL }
	States { Spawn: EST1 E -1; Stop; }
}
class EisCells : Ammo
{
	Default { Inventory.Amount 20; Inventory.MaxAmount 150; Ammo.BackpackAmount 0; Ammo.BackpackMaxAmount 150; Inventory.PickupSound "eis/getammo"; Inventory.PickupMessage ""; +INVENTORY.IGNORESKILL }
	States { Spawn: EST1 G -1; Stop; }
}
class EisFuelPickup : EisFuel {}
class EisRocketPickup : EisMissiles {}
class EisBatteryPickup : EisCells {}

// N_Projectile: 20 damage, sound 69 on impact
class EisPlayerFire : Actor
{
	Default { Radius 8; Height 8; Speed 12; Damage 0; Projectile; +BRIGHT; DeathSound "eis/adlib069"; }
	override int DoSpecialDamage(Actor target, int damage, Name damagetype) { return 20; }
	States { Spawn: WHGT FG 3; Loop; Death: WHGT G 3; Stop; }
}
// S_Projectile: a direct hit for 0-510, HitActorsAround 0-255 to everyone on the eight
// tiles around, sound 86
class EisPlayerRocket : Actor
{
	Default { Radius 8; Height 8; Speed 20; Damage 0; Projectile; DeathSound "eis/adlib086"; }
	override int DoSpecialDamage(Actor target, int damage, Name damagetype) { return GameHandler.WolfRandom() * 2; }
	void A_EisSplash()
	{
		int tx = int(floor(pos.x / 64)), ty = int(floor(pos.y / 64));
		BlockThingsIterator it = BlockThingsIterator.Create(self, 128);
		while (it.Next())
		{
			Actor mo = it.thing;
			if (!mo.bShootable || mo.health <= 0 || mo == target || mo.player) { continue; }
			int ax = int(floor(mo.pos.x / 64)), ay = int(floor(mo.pos.y / 64));
			if (abs(ax - tx) <= 1 && abs(ay - ty) <= 1) { mo.DamageMobj(self, target, GameHandler.WolfRandom(), 'None'); }
		}
	}
	States { Spawn: ROCK A 3 Bright; Loop; Death: ROCP A 3 Bright A_EisSplash; ROCP BC 3 Bright; Stop; }
}
// R_Projectile: 40 damage, sound 87 on a hit
class EisPlayerBolt : Actor
{
	Default { Radius 8; Height 8; Speed 16; Damage 0; Projectile; +BRIGHT; DeathSound "eis/digi46"; }
	override int DoSpecialDamage(Actor target, int damage, Name damagetype) { return 40; }
	States { Spawn: EBLT AB 3; Loop; Death: ROCP ABC 3; Stop; }
}

class EisFlamethrowerPickup : ClassicWeapon
{
	Default
	{
		Tag "Flamethrower";
		Inventory.PickupSound "eis/getweapon";
		+ClassicWeapon.DOGRIN // GetBonus: StatusDrawPic GOTGATLINGPIC for weapons 3-6
		Weapon.AmmoType "EisFuel";
		Weapon.AmmoGive 10;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 5;
		Weapon.SelectionOrder 3;
	}
	States
	{
		Spawn: EST1 B -1; Stop;
		Ready: E016 U 1 A_WeaponReady(); Loop;
		Select: E016 U 1 A_Raise(); Loop;
		Deselect: E016 U 1 A_Lower(); Loop;
		Fire:
			E016 V 3;
		Hold:
			E016 W 3 Bright { A_StartSound("eis/adlib069", CHAN_WEAPON); A_FireProjectile("EisPlayerFire", 0, false, 0, -8); A_FireGun(); }
			E016 X 3 A_ReFire();
			E016 Y 3;
			Goto Ready;
	}
}
class EisRocketLauncherPickup : ClassicWeapon
{
	Default
	{
		Tag "Panzerfaust";
		Inventory.PickupSound "eis/getweapon";
		+ClassicWeapon.DOGRIN // GetBonus: StatusDrawPic GOTGATLINGPIC for weapons 3-6
		Weapon.AmmoType "EisMissiles";
		Weapon.AmmoGive 2;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 6;
		Weapon.SelectionOrder 2;
		+Weapon.EXPLOSIVE
		+ClassicWeapon.NOREFIRE
	}
	States
	{
		Spawn: EST1 D -1; Stop;
		Ready: E016 Z 1 A_WeaponReady(); Loop;
		Select: E016 Z 1 A_Raise(); Loop;
		Deselect: E016 Z 1 A_Lower(); Loop;
		Fire:
			E017 A 3;
			E017 B 3 Bright { A_StartSound("eis/adlib085", CHAN_WEAPON); A_FireProjectile("EisPlayerRocket", 0, false, 0, -8); A_FireGun(); }
			E017 C 3;
			E017 D 3;
			E016 Z 0 A_Refire();
			Goto Ready;
	}
}
class EisBlitzPickup : ClassicWeapon
{
	Default
	{
		Tag "Blitzgewehr";
		Inventory.PickupSound "eis/getweapon";
		+ClassicWeapon.DOGRIN // GetBonus: StatusDrawPic GOTGATLINGPIC for weapons 3-6
		Weapon.AmmoType "EisCells";
		Weapon.AmmoGive 50;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 7;
		Weapon.SelectionOrder 1;
	}
	States
	{
		Spawn: EST1 F -1; Stop;
		Ready: E017 E 1 A_WeaponReady(); Loop;
		Select: E017 E 1 A_Raise(); Loop;
		Deselect: E017 E 1 A_Lower(); Loop;
		Fire:
			E017 F 3;
		Hold:
			E017 G 3 Bright { A_StartSound("eis/flamethrower", CHAN_WEAPON); A_FireProjectile("EisPlayerBolt", 0, false, 0, -8); A_FireGun(); }
			E017 H 3 A_ReFire();
			E017 I 3;
			Goto Ready;
	}
}

// Tiles 81..86 (pics 462..467, statinfo type 1 = block)
class EisStat81 : EisSolidStatic { States { Spawn: EST1 J -1; Stop; } }
class EisStat82 : EisSolidStatic { States { Spawn: EST1 K -1; Stop; } }
class EisStat83 : EisSolidStatic { States { Spawn: EST1 L -1; Stop; } }
class EisStat84 : EisSolidStatic { States { Spawn: EST1 M -1; Stop; } }
class EisStat85 : EisSolidStatic { States { Spawn: EST1 N -1; Stop; } }
class EisStat86 : EisSolidStatic { States { Spawn: EST1 O -1; Stop; } }

// --- Dead Corpses (tiles 334..338, _SpawnDeadDog/SS/Officer/Mutant/Robot) ----

class EisDeadDog     : EisDecorStatic { States { Spawn: WDOG K -1; Stop; } }
class EisDeadSS      : EisDecorStatic { States { Spawn: WBLU N -1; Stop; } }
class EisDeadOfficer : EisDecorStatic { States { Spawn: WWHT O -1; Stop; } }
class EisDeadMutant  : EisDecorStatic { States { Spawn: WMUT O -1; Stop; } }
class EisDeadRobot   : EisDecorStatic { States { Spawn: WBO3 K -1; Stop; } }

// --- Projectiles (_s_bolt1/2 = enum 451/452 = EBLT A/B) ----------------------

class EisBolt : Actor
{
	Default
	{
		Radius 10;
		Height 16;
		Speed 14;
		DamageFunction (Random[EisBolt](20, 45));
		Projectile;
		SeeSound "eis/missilefire";
		DeathSound "eis/missilehit";
	}
	States
	{
		Spawn:
			EBLT AB 3 Bright;
			Loop;
		Death:
			ROCP ABC 3 Bright;
			Stop;
	}
}

// Tile 23 (statinfo bonus type 23): EIS made the puddle drinkable. GetBonus: when health
// is 20 or less it heals 2 with SLURPIESND (61) and is used up; otherwise you walk over it.
class EisPuddle : Inventory
{
	Default { Radius 20; Height 16; Inventory.PickupMessage ""; Inventory.PickupSound ""; }
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || !toucher.player || toucher.health > 20) { return false; }
		toucher.GiveBody(2, 100);
		toucher.A_StartSound("eis/slurpie", CHAN_ITEM);
		GoAwayAndDie();
		return true;
	}
	States { Spawn: POL1 A -1; Stop; }
}

// --- Lab barriers (tiles 224..227) ---------------------------------------------
// WOLF3D.EXE _SpawnGhosts: EIS turned the four Pac-Man ghosts into two-frame animations
// (10 Wolf tics) that never move: a force field (224, s_blinkychase, GHO2), the acid stream
// (225, s_clydechase, GHO0: not solid, and T_Acid hurts the player for 2, 180 times in 256,
// within 2 tiles), a laser emitter (226, s_pinkychase, GHO3) and an electric arc (227,
// s_inkychase), VSWAP sprites 288-295 by their generic names. The solid ones are shootable with 30000 hit points, so
// shots stop at them.
class EisBarrier : Actor
{
	Default { Radius 32; Height 64; Health 30000; +SOLID; +SHOOTABLE; +NOBLOOD; +DONTTHRUST; +NOTAUTOAIMED; +INVULNERABLE; }
}
class EisForceField : EisBarrier { States { Spawn: E011 CD 5; Loop; } } // VSWAP sprites 288-289
class EisLaserEmitter : EisBarrier { States { Spawn: E011 EF 5; Loop; } } // 290-291
class EisElectricArc : EisBarrier
{
	States { Spawn: E011 IJ 5 Bright; Loop; } // 294-295
}
class EisAcidStream : Actor
{
	Default { +NOBLOCKMAP; +NOGRAVITY; }
	void A_EisAcid()
	{
		let p = players[consoleplayer].mo;
		if (!p || p.health <= 0) { return; }
		if (abs(p.pos.x - pos.x) > 128 || abs(p.pos.y - pos.y) > 128) { return; }
		if (GameHandler.WolfRandom() < 180) { p.DamageMobj(self, self, 2, 'None'); }
	}
	States { Spawn: E011 G 5 A_EisAcid; E011 H 5 A_EisAcid; Loop; } // 292-293
}

// --- Extra EIS Enemies (tiles 260..333, 215) ---------------------------------

// Tiles 260..283 (en_9 = Snow SS, obclass 12): 49 frames ESNW (enum 468..516),
// HP 100, 500 pts, SCHUTZAD/SSFIRE/LEBEN, drops MachineGun.
class EisSnowSS : SS
{
	Default
	{
		ClassicBase.BaseSprite "ESNW";
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.ScoreAmount 500;
		SeeSound "eis/schutzad";
		AttackSound "eis/ssfire";
		DeathSound "eis/leben";
		DropItem "WolfMachineGun";
	}

	// The engine only knows sprite names some state uses: register ESNW for BaseSprite
	States { RegisterSprite: ESNW A 0; Stop; }
}

// Tiles 284..307 (en_10 = Cyborg / Armored Soldier, obclass 13): 39 frames ECYB
// (enum 517..555, no stand/pain frames), HP 400/450/500/550, 1200 pts, 6-shot burst
// (eis/ssfire), silent sight, eis/cybdeath, drops EisClipBox (+25).
class EisCyborg : SS
{
	Default
	{
		ClassicBase.BaseSprite "ECYB";
		ClassicBase.SkillHealth 400, 450, 500, 550;
		ClassicBase.ScoreAmount 1200;
		PainChance 0;
		SeeSound "";
		AttackSound "eis/ssfire";
		DeathSound "eis/cybdeath";
		DropItem "EisClipBox";
	}
	States
	{
		Spawn:
			ECYB A 1 A_Look();
			Loop;
		Missile:
			ECYB G 15 A_FaceTarget();
			ECYB H 5 A_NaziShoot();
			ECYB I 5 A_NaziShoot();
			ECYB H 5 A_NaziShoot();
			ECYB I 5 A_NaziShoot();
			ECYB H 5 A_NaziShoot();
			ECYB I 5 A_NaziShoot();
			ECYB G 5;
			Goto Chase;
		Death:
			ECYB K 7 A_Scream();
			ECYB L 7 A_Fall();
			ECYB M 7;
			ECYB N -1;
			Stop;
	}
}

// Tiles 308..331 (en_11 = Scientist, obclass 14): 48 frames ESCI (enum 556..603),
// HP 50, 800 pts, eis/scisight, throws syringes (_T_SchabbThrow), eis/scideath, drops DogFood.
class EisScientist : Officer
{
	Default
	{
		ClassicBase.BaseSprite "ESCI";
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.ScoreAmount 800;
		SeeSound "eis/scisight";
		AttackSound "";
		DeathSound "eis/scideath";
		DropItem "DogFood";
	}
	States
	{
		Missile:
			ESCI G 15 A_FaceTarget();
			ESCI H 5 A_SpawnProjectile("Syringe", 30, 0, 0); // T_SchabbThrow: the TC's Syringe
			Goto Chase;
	}
}

// Tile 332 (_SpawnUber, obclass 34): Super-Soldier / Ubermutant boss, 13 frames EUBR
// (enum 604..616), HP 1050/1150/1250/1400, fast speed, 5000 pts, eis/bossfire,
// eis/uberdeath, drops YellowKey.
class EisUber : HansGrosse
{
	Default
	{
		ClassicBase.BaseSprite "EUBR";
		ClassicBase.SkillHealth 1050, 1150, 1250, 1400;
		ClassicBase.ScoreAmount 5000;
		Speed 4;
		SeeSound "";
		AttackSound "eis/bossfire";
		DeathSound "eis/uberdeath";
		DropItem "YellowKey";
	}
	States
	{
		Missile:
			EUBR E 15 A_FaceTarget();
			EUBR F 6 A_NaziShoot();
			EUBR G 6 A_NaziShoot();
			EUBR H 6 A_NaziShoot();
			EUBR G 6 A_NaziShoot();
			EUBR F 6 A_NaziShoot();
			EUBR E 6;
			Goto Chase;
		Death:
			EUBR I 7 A_Scream();
			EUBR J 7 A_Fall();
			EUBR KL 7;
			EUBR M -1;
			Stop;
	}
}

// Tile 333 (_SpawnTurret, obclass 30): Stationary Turret, 3 frames ETUR (enum 621..623),
// HP 100/150/200/250, 800 pts, 6-shot burst (eis/bossfire), explodes (ROCP A-C) with eis/turrdeath.
class EisTurret : HansGrosse
{
	Default
	{
		ClassicBase.BaseSprite "ETUR";
		ClassicBase.SkillHealth 100, 150, 200, 250;
		ClassicBase.ScoreAmount 800;
		Speed 0;
		SeeSound "";
		AttackSound "eis/bossfire";
		DeathSound "eis/turrdeath";
		DropItem "None";
	}
	States
	{
		Spawn:
			ETUR A 1 A_Look();
			Loop;
		Walk:
		Chase:
			ETUR A 5 A_NaziChase(null, "Missile");
			Loop;
		Missile:
			ETUR B 15 A_FaceTarget();
			ETUR C 5 A_NaziShoot();
			ETUR B 5 A_NaziShoot();
			ETUR C 5 A_NaziShoot();
			ETUR B 5 A_NaziShoot();
			ETUR C 5 A_NaziShoot();
			ETUR B 5 A_NaziShoot();
			ETUR A 5;
			Goto Chase;
		Death:
			ETUR A 0 A_Fall();
			ROCP A 3 Bright A_Scream();
			ROCP BC 3 Bright;
			Stop;
	}
}

// Tile 215 (_SpawnIron, obclass 29): Iron Knight final boss, EIRN (enum 617..620) +
// WBO8 (enum 360..369), HP 2450/2550/2650/3000, 5000 pts, alternating EisBolt zap
// and rocket+bullet volley, eis/ironsight / eis/irondeath, drops EisIronKey.
class EisIronKnight : Fettgesicht
{
	Default
	{
		ClassicBase.BaseSprite "WBO8";
		ClassicBase.SkillHealth 2450, 2550, 2650, 3000;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "eis/ironsight";
		AttackSound "eis/nazifire";
		DeathSound "eis/irondeath";
		DropItem "EisIronKey";
	}
	States
	{
		Spawn:
			EIRN A 1 A_Look();
			Loop;
		Chase:
			WBO8 A 0 A_StartSound("eis/mechstep", CHAN_BODY);
			WBO8 AAAAA 1 A_NaziChase(chance:16);
			WBO8 A 1;
			WBO8 BBBB 1 A_NaziChase(chance:16);
			WBO8 C 0 A_StartSound("eis/mechstep", CHAN_BODY);
			WBO8 CCCCC 1 A_NaziChase(chance:16);
			WBO8 C 1;
			WBO8 DDDD 1 A_NaziChase(chance:16);
			Loop;
		Missile:
			EIRN A 0 A_Jump(128, "Zap");
			EIRN A 15 A_FaceTarget();
			EIRN B 5 A_SpawnProjectile("WolfRocket", 30, 12, 0);
			EIRN D 5 A_NaziShoot();
			EIRN C 5 A_SpawnProjectile("WolfRocket", 30, -12, 0);
			EIRN D 5 A_NaziShoot();
			Goto Chase;
		Zap:
			EIRN A 15 A_FaceTarget();
			WBO8 E 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WBO8 F 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WBO8 E 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WBO8 F 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			EIRN A 5;
			Goto Chase;
		Death:
			WBO8 E 5 A_Scream();
			WBO8 FEF 5;
			EIRN A 40 A_Fall();
			WBO8 GHI 7;
			WBO8 J -1;
			Stop;
	}

	// WOLF3D.EXE _KillActor drops this; the TC's version of this boss ends the game in
	// Wolf3D, so its death never calls A_DeathDrop (with a drop item the level goes on)
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

// --- Stock EIS Enemy & Boss Subclasses (EIS sounds + WOLF3D.EXE HP/drops) ----

class EisGuard : Guard
{
	Default
	{
		SeeSound "eis/halt";
		AttackSound "eis/nazifire";
		DeathSound "eis/guarddeath";
	}
}

class EisOfficer : Officer
{
	Default
	{
		ClassicBase.SkillHealth 25, 25, 25, 25;
		SeeSound "eis/spion";
		AttackSound "eis/nazifire";
		DeathSound "eis/neinsovas";
	}
}

class EisSS : SS
{
	Default
	{
		SeeSound "eis/schutzad";
		AttackSound "eis/ssfire";
		DeathSound "eis/leben";
	}
}

class EisDog : Dog
{
	Default
	{
		SeeSound "eis/dogbark";
		AttackSound "eis/dogattack";
		DeathSound "eis/dogdeath";
	}
}

class EisMutant : Mutant
{
	Default
	{
		ClassicBase.SkillHealth 45, 55, 55, 65;
		AttackSound "eis/nazifire";
		DeathSound "eis/mutantdeath";
	}
}

class EisHans : HansGrosse
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "eis/gutentag";
		AttackSound "eis/bossfire";
		DeathSound "eis/mutti";
		DropItem "YellowKey";
	}
}

class EisGretel : GretelGrosse
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		ClassicBase.ScoreAmount 2000;
		SeeSound "eis/gretelsight";
		AttackSound "eis/bossfire";
		DeathSound "eis/greteldeath";
		DropItem "WolfChaingun";
	}
}

class EisSchabbs : DrSchabbs
{
	Default
	{
		ClassicBase.SkillHealth 500, 550, 600, 650;
		SeeSound "eis/schabbssight";
		DeathSound "eis/schabbsdeath";
		ClassicBoss.Projectile "EisBolt";
	}
}

class EisFatFace : Fettgesicht
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "";
		AttackSound "eis/bossfire";
		DeathSound "eis/fatdeath";
		DropItem "BlueKey";
	}

	// WOLF3D.EXE _KillActor drops this; the TC's version of this boss ends the game in
	// Wolf3D, so its death never calls A_DeathDrop (with a drop item the level goes on)
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class EisFakeHitler : FakeHitler
{
	Default
	{
		ClassicBase.SkillHealth 300, 350, 400, 450;
		ClassicBase.ScoreAmount 2000;
		SeeSound "eis/fakesight";
		AttackSound "eis/flamethrower";
		DeathSound "eis/fakedeath";
		DropItem "EisFlamethrowerPickup";
	}
}

class EisHitler : Hitler
{
	Default
	{
		ClassicBase.SkillHealth 500, 550, 600, 650;
		SeeSound "eis/mechasight";
		DeathSound "eis/hitlerdeath";
		DropItem "EisBronzeKey";
	}
	States
	{
		Missile:
			WHR2 G 15 A_FaceTarget();
			WHR2 H 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WHR2 I 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WHR2 H 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WHR2 I 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			WHR2 H 5 A_SpawnProjectile("EisBolt", 30, 0, 0);
			Goto Chase;
	}

	// WOLF3D.EXE _KillActor drops this; the TC's version of this boss ends the game in
	// Wolf3D, so its death never calls A_DeathDrop (with a drop item the level goes on)
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class EisMechaHitler : HitlerMech
{
	Default
	{
		ClassicBase.SkillHealth 800, 950, 1050, 1200;
		SeeSound "eis/mechasight";
		AttackSound "eis/bossfire";
		PainSound "eis/mechstep";
		DeathSound "eis/mechadeath";
	}
	States
	{
		Death:
			WHR1 H 5 A_Scream();
			WHR1 IJ 5;
			WHR1 K 0 A_SpawnItemEx("EisHitler");
			WHR1 K -1 A_NoBlocking();
			Stop;
	}
}
