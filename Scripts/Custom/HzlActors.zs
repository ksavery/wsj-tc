// Operation: Heimzahlung (WSJ) custom statics, armor, weapons, and enemies.
// Reverse-engineered from hzahlung.zip HZAHLUNG.EXE Borland TD 3.10 symbols:
// statinfo @ 0x3bd3c, _starthitpoints @ 0x3c1c8, wolfdigimap @ 0x3a6b4,
// _TakeDamage @ 0x14a4d (50% armor absorption), _GiveArmor @ 0x14ad7 (cap 100),
// _GetBonus @ 0x14d5e (helmet +25, jacket +75, vest +100, mine 25 dmg).

class HzlSolidStatic : Actor { Default { Radius 24; Height 64; +SOLID; } }
class HzlDecorStatic : Actor { Default { +NOINTERACTION; } }

// --- Pickups & Statics (statinfo[0], statinfo[49..72]) ----------------------

class HzlWater : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 2; Inventory.MaxAmount 22; Inventory.PickupSound "hzl/health1"; Inventory.PickupMessage "Drank some water (+2 Health)."; }
	States { Spawn: POL1 A -1; Stop; }
}

// GetBonus type 22: GiveWeapon(1), the pistol with 8 rounds (BJ starts with the knife only)
class HzlPistolPickup : WolfPistol
{
	Default { Weapon.AmmoGive 8; Inventory.PickupSound "hzl/getammo"; Inventory.PickupMessage "Picked up a Luger Pistol."; }
	States { Spawn: H023 D -1; Stop; }
}

class Hzl64ClipBox : WolfClip
{
	Default { Inventory.Amount 64; Inventory.PickupSound "hzl/getammo"; Inventory.PickupMessage "Picked up a 64-Round Ammo Crate!"; }
	States { Spawn: H023 E -1; Stop; }
}

class HzlFood2 : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 20; Inventory.MaxAmount 100; Inventory.PickupSound "hzl/health1"; Inventory.PickupMessage "Picked up Rations (+20 Health)."; }
	States { Spawn: H023 F -1; Stop; }
}

class HzlFirstAid2 : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 15; Inventory.MaxAmount 100; Inventory.PickupSound "hzl/health2"; Inventory.PickupMessage "Picked up a Field Medkit (+15 Health)."; }
	States { Spawn: H023 G -1; Stop; }
}

// Locks match keys by exact class or species, not parent class
class HzlBronzeKey : RedKey
{
	Default { Species "RedKey"; Inventory.PickupMessage "Picked up the Bronze Key."; Inventory.PickupSound "hzl/getkey"; }
	States { Spawn: H023 H -1; Stop; }
}

class HzlSpecialKey : GreenKey
{
	Default { Species "GreenKey"; Inventory.PickupMessage "Picked up the Silver Key."; Inventory.PickupSound "hzl/getkey"; }
	States { Spawn: H023 I -1; Stop; }
}

// Landmine (bo_mine, tile 79, pic 1): deals 25 damage and detonates on touch
class HzlLandmine : CustomInventory
{
	Default
	{
		Radius 20;
		Height 16;
		+Inventory.ALWAYSPICKUP
		Inventory.PickupMessage "Stepped on a landmine!";
		Inventory.PickupSound "hzl/explode";
	}
	States
	{
		Spawn:
			H000 B -1;
			Stop;
		Pickup:
			TNT1 A 0 { A_DamageSelf(25, 'Explosive'); }
			Stop;
	}
}

// Armor pickups: HZAHLUNG.EXE _TakeDamage splits damage 50/50 while armor > 0,
// _GiveArmor caps at 100; _GetBonus gives +25 (helmet), +75 (jacket), +100 (vest).
class HzlHelmetArmor : BasicArmorBonus
{
	Default
	{
		Radius 20;
		Height 64;
		Armor.SavePercent 50.0;
		Armor.SaveAmount 25;
		Armor.MaxSaveAmount 100;
		Inventory.PickupMessage "Picked up a Steel Helmet (+25 Armor).";
		Inventory.PickupSound "hzl/bonus1";
	}
	States { Spawn: H023 J -1; Stop; }
}

class HzlJacketArmor : BasicArmorBonus
{
	Default
	{
		Radius 20;
		Height 64;
		Armor.SavePercent 50.0;
		Armor.SaveAmount 75;
		Armor.MaxSaveAmount 100;
		Inventory.PickupMessage "Picked up a Flak Jacket (+75 Armor).";
		Inventory.PickupSound "hzl/bonus1";
	}
	States { Spawn: H023 K -1; Stop; }
}

class HzlVestArmor : BasicArmorBonus
{
	Default
	{
		Radius 20;
		Height 64;
		Armor.SavePercent 50.0;
		Armor.SaveAmount 100;
		Armor.MaxSaveAmount 100;
		Inventory.PickupMessage "Picked up a Combat Vest (+100 Armor).";
		Inventory.PickupSound "hzl/bonus1";
	}
	States { Spawn: H023 L -1; Stop; }
}

class HzlBookDesk       : HzlSolidStatic { States { Spawn: H025 L -1; Stop; } }
class HzlTypewriterDesk : HzlSolidStatic { States { Spawn: H025 M -1; Stop; } }
class HzlToilet         : HzlSolidStatic { States { Spawn: H025 N -1; Stop; } }
class HzlBlackFlag      : HzlSolidStatic { States { Spawn: H025 O -1; Stop; } }
class HzlLightBulb      : HzlDecorStatic { States { Spawn: H025 P -1; Stop; } }
class HzlPanzerTank     : HzlSolidStatic { States { Spawn: WHR1 A -1; Stop; } }

// Extra statics mapped by ScanInfoPlane tiles 100..105 -> statinfo[67..72]
class HzlStat100 : HzlSolidStatic { States { Spawn: H025 W -1; Stop; } }
class HzlStat101 : HzlSolidStatic { States { Spawn: H025 X -1; Stop; } }
class HzlStat102 : HzlDecorStatic { States { Spawn: H025 Y -1; Stop; } }
class HzlStat103 : HzlDecorStatic { States { Spawn: H025 Z -1; Stop; } }
class HzlStat104 : HzlDecorStatic { States { Spawn: H025 Z -1; Stop; } }
class HzlStat105 : HzlSolidStatic { States { Spawn: H026 A -1; Stop; } }

// --- Custom Weapons (bo_sten tile 88 HUD HSTN A..E, bo_mg42 tile 72) --------

class HzlWeaponBase : ClassicWeapon
{
	Default
	{
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoUse 1;
		+Weapon.NOAUTOFIRE
		+ClassicWeapon.NOREFIRE
		Inventory.PickupSound "hzl/bonus1";
	}

	action void A_HzlHitscan(Sound snd, int dmgScale)
	{
		A_StartSound(snd, CHAN_WEAPON);
		if (!invoker.DepleteAmmo(false, true)) { return; }
		A_AlertMonsters();

		FTranslatedLineTarget t;
		AimLineAttack(angle, 2048, t, 0, ALF_CHECK3D);
		Actor victim = t.linetarget;
		if (!victim) { return; }

		Vector2 d = Vec2To(victim);
		int dist = int(max(abs(d.x), abs(d.y)) / 64);
		int damage;
		if (dist < 2) { damage = (GameHandler.WolfRandom() / 4) * dmgScale / 10; }
		else if (dist < 4) { damage = (GameHandler.WolfRandom() / 6) * dmgScale / 10; }
		else
		{
			if (GameHandler.WolfRandom() / 12 < dist) { return; }
			damage = (GameHandler.WolfRandom() / 6) * dmgScale / 10;
		}
		if (damage < 1) { damage = 1; }
		victim.DamageMobj(self, self, damage, 'Hitscan', DMG_THRUSTLESS);
	}

	action state A_HzlRepeat()
	{
		if (player && (player.cmd.buttons & BT_ATTACK) && invoker.CheckAmmo(PrimaryFire, false, true)) { return ResolveState("Hold"); }
		return null;
	}
}

// Sten Gun (bo_sten, tile 88, pickup H025 Q, HUD HSTN A..E, sound hzl/sten)
class HzlStenGun : HzlWeaponBase
{
	Default
	{
		Tag "Sten Gun";
		Weapon.AmmoGive 32; // GiveWeapon(4): GiveAmmo(32)
		Weapon.SelectionOrder 3;
		Weapon.SlotNumber 5;
		Inventory.PickupMessage "Picked up the Sten Gun!";
	}

	States
	{
		Spawn:
			H025 Q -1;
			Stop;
		Select:
			HSTN A 1 A_Raise();
			Loop;
		Deselect:
			HSTN A 1 A_Lower();
			Loop;
		Ready:
			HSTN A 1 A_WeaponReady();
			Loop;
		Fire:
			HSTN B 3;
		Hold:
			HSTN C 3 Bright A_HzlHitscan("hzl/sten", 10);
			HSTN D 3 A_HzlRepeat();
			HSTN E 3;
			Goto Ready;
	}
}

// Mounted MG42 pickup (bo_mg42, tile 72, pickup H023 C; uses heavy rapid fire)
class HzlMG42Weapon : HzlWeaponBase
{
	Default
	{
		Tag "MG42";
		Weapon.AmmoGive 32;
		Weapon.SelectionOrder 2;
		Weapon.SlotNumber 6;
		Inventory.PickupMessage "Picked up the MG42!";
	}

	States
	{
		Spawn:
			H023 C -1;
			Stop;
		Select:
			HSTN A 1 A_Raise();
			Loop;
		Deselect:
			HSTN A 1 A_Lower();
			Loop;
		Ready:
			HSTN A 1 A_WeaponReady();
			Loop;
		Fire:
			HSTN B 2;
		Hold:
			HSTN C 2 Bright A_HzlHitscan("hzl/gatling", 12);
			HSTN D 2 A_HzlRepeat();
			HSTN E 2;
			Goto Ready;
	}
}

// --- Custom Enemies (VSWAP blocks HIN1/HIN2/HOF2/HOF3/HOF4/HMG2/HSS2) -------

class HzlInfantry1 : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.ScoreAmount 100;
		ClassicBase.BaseSprite "HIN1";
		Speed 3;
		SeeSound "hzl/halt";
		AttackSound "hzl/nazifire";
		DeathSound "hzl/death1";
		DropItem "WolfClip";
	}

	States
	{
		// HZAHLUNG.EXE: stand, path, chase and death as stock (the TC's); the attack is its
		// own (_s_*shoot*: T_Shoot on the H frames, A_Shout / A_Order alert the others)
		Missile:
			HIN1 G 10 { A_FaceTarget(); A_AlertMonsters(); }
			HIN1 H 10 Bright A_NaziShoot();
			HIN1 I 5 A_FaceTarget();
			HIN1 H 5 Bright A_NaziShoot();
			HIN1 I 5 A_FaceTarget();
			HIN1 H 5 Bright A_NaziShoot();
			HIN1 I 5 A_FaceTarget();
			HIN1 H 5 Bright A_NaziShoot();
			HIN1 I 5 A_FaceTarget();
			Goto Chase;
		// one pain frame; KillActor gives them the guard's death
		Pain:
			HIN1 F 5 A_Pain();
			Goto Chase;
		Death:
			WBRN A 0 A_DeathDrop();
			WBRN K 8 A_DeathScream();
			WBRN L 7;
			WBRN M 8;
		Dead:
			WBRN N -1;
			Stop;
	}
}

class HzlInfantry2 : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.ScoreAmount 100;
		ClassicBase.BaseSprite "HIN2";
		Speed 3;
		SeeSound "hzl/halt2";
		AttackSound "hzl/nazifire";
		DeathSound "hzl/death2";
		DropItem "WolfClip";
	}

	States
	{
		// HZAHLUNG.EXE: stand, path, chase and death as stock (the TC's); the attack is its
		// own (_s_*shoot*: T_Shoot on the H frames, A_Shout / A_Order alert the others)
		Missile:
			HIN2 G 10 { A_FaceTarget(); A_AlertMonsters(); }
			HIN2 H 10 Bright A_NaziShoot();
			HIN2 I 5 A_FaceTarget();
			HIN2 H 5 Bright A_NaziShoot();
			HIN2 I 5 A_FaceTarget();
			HIN2 H 5 Bright A_NaziShoot();
			HIN2 I 5 A_FaceTarget();
			HIN2 H 5 Bright A_NaziShoot();
			HIN2 I 5 A_FaceTarget();
			Goto Chase;
		// one pain frame; KillActor gives them the guard's death
		Pain:
			HIN2 F 5 A_Pain();
			Goto Chase;
		Death:
			WBRN A 0 A_DeathDrop();
			WBRN K 8 A_DeathScream();
			WBRN L 7;
			WBRN M 8;
		Dead:
			WBRN N -1;
			Stop;
	}
}

class HzlOfficer2 : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 75, 75, 75, 75;
		ClassicBase.ScoreAmount 400;
		ClassicBase.BaseSprite "HOF2";
		Speed 5;
		SeeSound "hzl/intruder";
		AttackSound "hzl/nazifire";
		DeathSound "hzl/death4";
		DropItem "WolfClip";
	}

	States
	{
		// HZAHLUNG.EXE: stand, path, chase and death as stock (the TC's); the attack is its
		// own (_s_*shoot*: T_Shoot on the H frames, A_Shout / A_Order alert the others)
		Missile:
			HOF2 G 3 A_FaceTarget();
			HOF2 H 10 Bright A_NaziShoot();
			HOF2 I 5 A_FaceTarget();
			HOF2 H 10 Bright A_NaziShoot();
			HOF2 I 5 { A_FaceTarget(); A_AlertMonsters(); }
			Goto Chase;
	}
}

class HzlSS2 : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.ScoreAmount 500;
		ClassicBase.BaseSprite "HSS2";
		Speed 4;
		SeeSound "hzl/stophim";
		AttackSound "hzl/ssfire";
		DeathSound "hzl/death5";
		DropItem "WolfClip";
	}

	States
	{
		// HZAHLUNG.EXE: stand, path, chase and death as stock (the TC's); the attack is its
		// own (_s_*shoot*: T_Shoot on the H frames, A_Shout / A_Order alert the others)
		Missile:
			HSS2 G 10 A_FaceTarget();
			HSS2 H 10 Bright A_NaziShoot();
			HSS2 I 10 A_FaceTarget();
			Goto Chase;
	}
}

class HzlOfficer3 : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.ScoreAmount 400;
		ClassicBase.BaseSprite "HOF3";
		Speed 4;
		SeeSound "hzl/american";
		AttackSound "hzl/nazifire";
		DeathSound "hzl/death4";
		DropItem "WolfClip";
	}

	States
	{
		Spawn:
		Spawn.Stand:
			HOF3 A 4 A_Look();
			Loop;
		Chase:
			HOF3 A 5 A_NaziChase();
			HOF3 B 5 A_NaziChase();
			HOF3 C 5 A_NaziChase();
			HOF3 D 5 A_NaziChase();
			Loop;
		Missile:
			HOF3 E 8 A_FaceTarget();
			HOF3 F 10 Bright A_NaziShoot();
			HOF3 G 6;
			Goto Chase;
		Pain:
			HOF3 H 5 A_Pain();
			Goto Chase;
		Death:
			WWHT J 4 A_DeathScream();
			WWHT K 4;
			WWHT L 4;
			WWHT M -1;
			Stop;
	}
}

class HzlOfficer4 : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.ScoreAmount 500;
		ClassicBase.BaseSprite "HOF4";
		Speed 4;
		SeeSound "hzl/american2";
		AttackSound "hzl/ssfire";
		DeathSound "hzl/death5";
		DropItem "WolfClip";
	}

	States
	{
		Spawn:
		Spawn.Stand:
			HOF4 A 4 A_Look();
			Loop;
		Chase:
			HOF4 A 5 A_NaziChase();
			HOF4 B 5 A_NaziChase();
			HOF4 C 5 A_NaziChase();
			HOF4 D 5 A_NaziChase();
			Loop;
		Missile:
			HOF4 E 8 A_FaceTarget();
			HOF4 F 10 Bright A_NaziShoot();
			HOF4 G 6;
			Goto Chase;
		Pain:
			HOF4 H 5 A_Pain();
			Goto Chase;
		Death:
			WMUT J 4 A_DeathScream();
			WMUT K 4;
			WMUT L 4;
			WMUT M -1;
			Stop;
	}
}

// Stationary tripod MG42 gunner (en_mg42, HP 200/300/400/500, sprites 597..599)
class HzlMG42Guard : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 200, 300, 400, 500;
		ClassicBase.ScoreAmount 500;
		ClassicBase.BaseSprite "HMG2";
		Speed 0;
		SeeSound "hzl/killhim";
		AttackSound "hzl/bossfire";
		DeathSound "hzl/death1";
		DropItem "WolfClip";
	}

	States
	{
		Spawn:
		Spawn.Stand:
			HMG2 A 4 A_Look();
			Loop;
		Chase:
			HMG2 A 5 A_NaziChase();
			Loop;
		Missile:
			HMG2 B 5 Bright A_NaziShoot();
			HMG2 C 5 Bright A_NaziShoot();
			HMG2 B 5 Bright A_NaziShoot();
			HMG2 C 5 Bright A_NaziShoot();
			HMG2 B 5 Bright A_NaziShoot();
			HMG2 C 5 Bright A_NaziShoot();
			Goto Chase;
		Pain:
			HMG2 A 5 A_Pain();
			Goto Chase;
		Death:
			WBRN J 4 A_DeathScream();
			WBRN K 4;
			WBRN L 4;
			WBRN F -1;
			Stop;
	}
}

// Alarm box (en_alarm, HP 5/10/15/20, sprites 659..660): alerts nearby enemies
class HzlAlarmGuard : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 5, 10, 15, 20;
		ClassicBase.ScoreAmount 100;
		ClassicBase.BaseSprite "H025";
		Speed 0;
		SeeSound "hzl/alarm";
		DeathSound "hzl/explode";
	}

	States
	{
		Spawn:
		Spawn.Stand:
			H025 J 4 A_Look();
			Loop;
		Chase:
			H025 J 35 { A_StartSound("hzl/alarm", CHAN_VOICE); A_AlertMonsters(1024); }
			H025 K 35;
			Loop;
		Missile:
			H025 J 10 { A_StartSound("hzl/alarm", CHAN_VOICE); A_AlertMonsters(1024); }
			Goto Chase;
		Pain:
			H025 K 5 A_Pain();
			Goto Chase;
		Death:
			H025 K 4 A_DeathScream();
			H025 K -1;
			Stop;
	}
}

// Prison Guard (en_pguard, HP 50, sprites 338..340 / 364..365)
class HzlPGuard : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.ScoreAmount 100;
		ClassicBase.BaseSprite "H013";
		Speed 3;
		SeeSound "hzl/schnell";
		AttackSound "hzl/nazifire";
		DeathSound "hzl/death1";
		DropItem "WolfClip";
	}

	States
	{
		Spawn:
		Spawn.Stand:
			WHR1 E 4 A_Look();
			Loop;
		Chase:
			WHR1 E 5 A_NaziChase();
			WHR1 F 5 A_NaziChase();
			WHR1 G 5 A_NaziChase();
			WBO8 E 5 A_NaziChase();
			Loop;
		Missile:
			WBO8 F 10 Bright A_NaziShoot();
			Goto Chase;
		Pain:
			WHR1 E 5 A_Pain();
			Goto Chase;
		Death:
			WBRN J 4 A_DeathScream();
			WBRN K 4;
			WBRN L 4;
			WBRN F -1;
			Stop;
	}
}

// Spectre (SpawnSpectre, tile 224, sprites 296..299)
class HzlSpectre : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.ScoreAmount 200;
		ClassicBase.BaseSprite "H011";
		Speed 4;
		RenderStyle "Translucent";
		Alpha 0.65;
		SeeSound "hzl/kook";
		AttackSound "hzl/nazifire";
		DeathSound "hzl/death1";
	}

	States
	{
		Spawn:
		Spawn.Stand:
			WBOS A 4 A_Look();
			Loop;
		Chase:
			WBOS A 5 A_NaziChase();
			WBOS B 5 A_NaziChase();
			WBOS C 5 A_NaziChase();
			WBOS D 5 A_NaziChase();
			Loop;
		Missile:
			WBOS A 10 Bright A_NaziShoot();
			Goto Chase;
		Death:
			WBOS H 4 A_DeathScream();
			WBOS I 4;
			WBOS J -1;
			Stop;
	}
}

// --- Per-game stock-type weapons & enemies using HZL's own sounds -----------
// Avoids overriding global TC sound names while playing HZL's digitized/AdLib sounds.

class HzlMachineGun : WolfMachineGun { Default { Weapon.AmmoGive 16; AttackSound "hzl/machinegun"; Inventory.PickupSound "hzl/getmachine"; } }
class HzlChaingun   : WolfChaingun   { Default { Weapon.AmmoGive 64; AttackSound "hzl/gatling";    Inventory.PickupSound "hzl/getgatling"; } }

class HzlGuard : Guard
{
	Default { ClassicBase.SkillHealth 50, 50, 50, 50; SeeSound "hzl/halt"; AttackSound "hzl/nazifire"; DeathSound "hzl/death1"; }
}
class HzlOfficer : Officer
{
	Default { ClassicBase.SkillHealth 50, 50, 50, 50; SeeSound "hzl/spy"; AttackSound "hzl/nazifire"; DeathSound "hzl/death2"; }
}
class HzlSS : SS
{
	Default { ClassicBase.SkillHealth 100, 100, 100, 100; SeeSound "hzl/stophim"; AttackSound "hzl/ssfire"; DeathSound "hzl/killhim"; }
}
class HzlDog : Dog
{
	Default { ClassicBase.SkillHealth 50, 50, 50, 50; SeeSound "hzl/schwein"; DeathSound "hzl/kook"; }
}
class HzlMutant : Mutant
{
	Default { ClassicBase.SkillHealth 100, 100, 100, 100; AttackSound "hzl/nazifire"; DeathSound "hzl/death2"; }
}
class HzlHans : HansGrosse
{
	Default { ClassicBase.SkillHealth 850, 950, 1050, 1200; SeeSound "hzl/gutentag"; AttackSound "hzl/bossfire"; DeathSound "hzl/mutti"; }
}
class HzlSchabbs : DrSchabbs
{
	Default { ClassicBase.SkillHealth 1450, 1550, 1650, 2000; SeeSound "hzl/schabbssight"; AttackSound "hzl/schabbsthrow"; DeathSound "hzl/death2"; }
}
class HzlFakeHitler : FakeHitler
{
	Default { ClassicBase.SkillHealth 200, 300, 400, 500; SeeSound "hzl/fakesight"; AttackSound "hzl/flamethrower"; DeathSound "hzl/death2"; }
}
class HzlHitler : HitlerMech
{
	Default { ClassicBase.SkillHealth 800, 950, 1050, 1200; SeeSound "hzl/hitlersight"; AttackSound "hzl/bossfire"; DeathSound "hzl/death2"; }
}
class HzlGift : Giftmacher
{
	Default { ClassicBase.SkillHealth 1250, 1350, 1450, 1600; SeeSound "hzl/giftsight"; AttackSound "hzl/missilefire"; DeathSound "hzl/death2"; }
}
class HzlGretel : GretelGrosse
{
	Default { ClassicBase.SkillHealth 950, 1050, 1150, 1300; SeeSound "hzl/gretelsight"; AttackSound "hzl/bossfire"; DeathSound "hzl/death2"; }
}
class HzlFatFace : Fettgesicht
{
	Default { ClassicBase.SkillHealth 850, 950, 1050, 1200; SeeSound "hzl/fatsight"; AttackSound "hzl/bossfire"; DeathSound "hzl/death2"; }
}

// HZAHLUNG.EXE GetBonus (TD symbols): a clip gives 32, a used clip 16 (ammo up to 500,
// GiveAmmo), the first aid kit 30 (the second kind 15), food 10 (the rations 20); the MG42
// lying about (statinfo type 21) is no pickup at all
class HzlClip : WolfClip { Default { Inventory.Amount 32; Inventory.PickupSound "hzl/getammo"; } States { Spawn: CCLI A -1; Stop; } }
class HzlClip2 : WolfClip { Default { Inventory.Amount 16; Inventory.PickupSound "hzl/getammo"; } States { Spawn: CCLI A -1; Stop; } }
class HzlFirstAid : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 30; Inventory.MaxAmount 100; Inventory.PickupSound "hzl/health2"; }
	States { Spawn: HLTH E -1; Stop; }
}
class HzlMG42Static : HzlDecorStatic { States { Spawn: H023 C -1; Stop; } }

// HZAHLUNG.EXE NewGame and Died: every life starts with the knife only, no ammo, no armor
class HzlFreshLife : Inventory { Default { +INVENTORY.UNTOSSABLE; Inventory.MaxAmount 1; } }

class HzlAmmoLimit : EventHandler
{
	override void PlayerRespawned(PlayerEvent e) { PlayerEntered(e); }

	override void PlayerEntered(PlayerEvent e)
	{
		if (WsjTcGame.CurrentFamily() != "HZL") { return; }
		let p = players[e.PlayerNumber].mo;
		if (!p || p.FindInventory("HzlFreshLife")) { return; }
		p.GiveInventory("HzlFreshLife", 1);
		static const Name guns[] = { 'WolfPistol', 'HzlPistolPickup', 'WolfMachineGun', 'HzlMachineGun', 'WolfChaingun', 'HzlChaingun', 'HzlStenGun' };
		for (int i = 0; i < guns.Size(); i++)
		{
			let w = p.FindInventory(guns[i]);
			if (w) { p.RemoveInventory(w); w.Destroy(); }
		}
		p.SetInventory("WolfClip", 0);
		p.TakeInventory("BasicArmor", 999);
		let k = Weapon(p.FindInventory("WolfKnife"));
		if (k) { p.player.ReadyWeapon = k; p.player.PendingWeapon = WP_NOCHANGE; p.player.SetPSprite(PSP_WEAPON, k.GetReadyState()); }
	}

	override void WorldTick()
	{
		if (level.maptime % 35 != 1) { return; }
		if (WsjTcGame.CurrentFamily() != "HZL") { return; }
		for (int i = 0; i < MAXPLAYERS; i++)
		{
			if (!playeringame[i] || !players[i].mo) { continue; }
			let clip = players[i].mo.FindInventory("WolfClip");
			if (!clip) { clip = players[i].mo.GiveInventoryType("WolfClip"); if (clip) { clip.Amount = 0; } }
			if (clip) { clip.MaxAmount = 500; }
		}
	}
}

// Enemy base sprites (ClassicBase.BaseSprite) the engine only knows once a state uses them
// (as the TC's own ClassicBase SpriteList); without this those enemies had no sprite
class HzlSpriteList : Actor
{
	States
	{
		SpriteList:
			H011 A 0;
			H013 A 0;
			H025 A 0;
			HIN1 A 0;
			HIN2 A 0;
			HMG2 A 0;
			HOF2 A 0;
			HOF3 A 0;
			HOF4 A 0;
			HSS2 A 0;
		Stop;
	}
}
