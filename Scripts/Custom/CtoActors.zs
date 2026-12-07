// Castle Totenkopf v1.2 (WSJ) custom statics, pickups, weapons, and enemies.
// Reverse-engineered from totenkopfv12.zip WOLF3D.EXE Borland TD 3.10 symbols:
// _statinfo @ 0x3c5ee, _starthitpoints @ 0x3c75a, DigiMap @ 0x3ad94,
// _s_sso/_s_wss/_s_wsso/_s_sci @ 0x3d0da..0x3d6fa.

class CtoSolidStatic : Actor { Default { Radius 24; Height 64; +SOLID; } }
class CtoDecorStatic : Actor { Default { +NOINTERACTION; } }

// --- Pickups & Statics (statinfo[0], statinfo[48..64]) ----------------------

// GetBonus type 25: only at 20 health or less (+2); gibs (type 2) at 10 or less (+1)
class CtoWater : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 2; Inventory.MaxAmount 22; Inventory.PickupSound "cto/health1"; Inventory.PickupMessage "Drank some water (+2 Health)."; }
	States { Spawn: POL1 A -1; Stop; }
}

class CtoClip2 : WolfClip
{
	Default { Inventory.Amount 4; Inventory.PickupSound "cto/getammo"; }
	States { Spawn: CCLI A -1; Stop; }
}

class CtoRifleAmmo : Ammo
{
	Default
	{
		Inventory.Amount 5;
		Inventory.MaxAmount 99;
		Ammo.BackpackAmount 5;
		Ammo.BackpackMaxAmount 99;
		Inventory.PickupSound "cto/getammo";
		Inventory.PickupMessage "Picked up a Rifle Clip (+5).";
	}
	States { Spawn: K017 G -1; Stop; }
}

class CtoRifleBox : CtoRifleAmmo
{
	Default
	{
		Inventory.Amount 25;
		Inventory.PickupMessage "Picked up a Box of Rifle Rounds (+25).";
	}
	States { Spawn: K017 H -1; Stop; }
}

class Cto25ClipBox : WolfClip
{
	Default
	{
		Inventory.Amount 25;
		Inventory.PickupSound "cto/getammo";
		Inventory.PickupMessage "Picked up a 25-Round Ammo Box.";
	}
	States { Spawn: K025 B -1; Stop; }
}

class CtoOpTable1 : CtoSolidStatic { States { Spawn: K025 C -1; Stop; } }
class CtoOpTable2 : CtoSolidStatic { States { Spawn: K025 D -1; Stop; } }
class CtoOpTable3 : CtoSolidStatic { States { Spawn: K025 E -1; Stop; } }

// Locks match keys by exact class or species, not parent class
class CtoBronzeKey : RedKey
{
	Default { Species "RedKey"; Inventory.PickupMessage "Picked up the Bronze Key."; Inventory.PickupSound "cto/getkey"; }
	States { Spawn: K025 F -1; Stop; }
}

class CtoSpecialKey : GreenKey
{
	Default { Species "GreenKey"; Inventory.PickupMessage "Picked up the Pass Key."; Inventory.PickupSound "cto/getkey"; }
	States { Spawn: K025 G -1; Stop; }
}

class CtoBioBarrel : CtoSolidStatic { States { Spawn: K025 L -1; Stop; } }
class CtoCorpse1   : CtoDecorStatic { States { Spawn: K025 M -1; Stop; } }

class CtoGibs : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 1; Inventory.MaxAmount 11; Inventory.PickupSound "cto/health1"; }
	States { Spawn: K025 N -1; Stop; }
}

class CtoCorpse2 : CtoDecorStatic { States { Spawn: K025 O -1; Stop; } }
class CtoCorpse3 : CtoDecorStatic { States { Spawn: K025 P -1; Stop; } }
class CtoCorpse4 : CtoDecorStatic { States { Spawn: K025 Q -1; Stop; } }

// Dead enemy decorative tiles (ScanInfoPlane 344..353)
class CtoDeadDog             : CtoDecorStatic { States { Spawn: WDOG G -1; Stop; } }
class CtoDeadSS              : CtoDecorStatic { States { Spawn: WBLU I -1; Stop; } }
class CtoDeadOfficer         : CtoDecorStatic { States { Spawn: GHO2 A -1; Stop; } }
class CtoDeadMutant          : CtoDecorStatic { States { Spawn: WMUT P -1; Stop; } }
class CtoDeadScientist       : CtoDecorStatic { States { Spawn: KSCI N -1; Stop; } }
class CtoDeadSSOfficer       : CtoDecorStatic { States { Spawn: KSSO N -1; Stop; } }
class CtoDeadWaffenSS        : CtoDecorStatic { States { Spawn: KWSS N -1; Stop; } }
class CtoDeadWaffenSSOfficer : CtoDecorStatic { States { Spawn: KWSO N -1; Stop; } }
class CtoHeadless            : CtoDecorStatic { States { Spawn: K025 M -1; Stop; } }
class CtoGuardHead           : CtoDecorStatic { States { Spawn: K025 O -1; Stop; } }

// --- Custom Weapons (VSWAP sprites 436..447) --------------------------------

class CtoWeaponBase : ClassicWeapon
{
	Default
	{
		Weapon.AmmoUse 1;
		+Weapon.NOAUTOFIRE
		+ClassicWeapon.NOREFIRE
		Inventory.PickupSound "cto/getmachine";
	}

	action void A_CtoHitscan(Sound snd, int dmgScale)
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

	action state A_CtoRepeat()
	{
		if (player && (player.cmd.buttons & BT_ATTACK) && invoker.CheckAmmo(PrimaryFire, false, true)) { return ResolveState("Hold"); }
		return null;
	}
}

// Mauser Rifle (bo_rifle, tile 72, pickup K017 E, HUD KRIF A..E)
class CtoRifle : CtoWeaponBase
{
	Default
	{
		Tag "Mauser Rifle";
		Weapon.AmmoType "CtoRifleAmmo";
		Weapon.AmmoGive 5; // GiveWeapon(4): GiveExtraAmmo(5)
		Weapon.SelectionOrder 3;
		Weapon.SlotNumber 5;
		Inventory.PickupMessage "Picked up the Mauser Rifle!";
	}

	States
	{
		Spawn:
			K017 E -1;
			Stop;
		Select:
			KRIF A 1 A_Raise();
			Loop;
		Deselect:
			KRIF A 1 A_Lower();
			Loop;
		Ready:
			KRIF A 1 A_WeaponReady();
			Loop;
		Fire:
			KRIF B 4;
			KRIF C 4 Bright A_CtoHitscan("cto/rifle", 16);
			KRIF D 6;
			KRIF E 6;
			Goto Ready;
	}
}

// Assault Rifle (bo_assault, tile 73, pickup K017 F, HUD KASL A..E)
class CtoAssaultRifle : CtoWeaponBase
{
	Default
	{
		Tag "Assault Rifle";
		Weapon.AmmoType "CtoRifleAmmo"; // T_Attack: weapons 4 and 5 use the extra (rifle) ammo
		Weapon.AmmoGive 10; // GiveWeapon(5): GiveExtraAmmo(10)
		Weapon.SelectionOrder 2;
		Weapon.SlotNumber 6;
		Inventory.PickupMessage "Picked up the Assault Rifle!";
	}

	States
	{
		Spawn:
			K017 F -1;
			Stop;
		Select:
			KASL A 1 A_Raise();
			Loop;
		Deselect:
			KASL A 1 A_Lower();
			Loop;
		Ready:
			KASL A 1 A_WeaponReady();
			Loop;
		Fire:
			KASL B 3;
		Hold:
			KASL C 3 Bright A_CtoHitscan("cto/assault", 11);
			KASL D 3 A_CtoRepeat();
			KASL E 3;
			Goto Ready;
	}
}

// --- Custom Enemies (VSWAP 49-sprite blocks KSSO/KWSS/KWSO/KSCI) ------------

class CtoSSOfficer : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.ScoreAmount 500;
		ClassicBase.BaseSprite "KSSO";
		Speed 4;
		SeeSound "cto/ssosight";
		AttackSound "cto/ssfire";
		DeathSound "cto/death1";
		DropItem "WolfClip";
	}

	States
	{
		// WOLF3D.EXE: stand, path, chase, pain and death are stock (the TC's); the attack is
		// its own (T_Shoot on the H frames)
		Missile:
			KSSO G 5 A_FaceTarget();
			KSSO H 10 Bright A_NaziShoot();
			KSSO I 5 A_FaceTarget();
			KSSO H 5 Bright A_NaziShoot();
			KSSO I 5 A_FaceTarget();
			KSSO H 5 Bright A_NaziShoot();
			KSSO I 5 A_FaceTarget();
			KSSO H 5 Bright A_NaziShoot();
			KSSO I 5 A_FaceTarget();
			Goto Chase;
	}
}

class CtoWaffenSS : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 200, 200, 200, 200;
		ClassicBase.ScoreAmount 700;
		ClassicBase.BaseSprite "KWSS";
		Speed 3;
		SeeSound "cto/stehbleib";
		AttackSound "cto/waffenfire";
		DeathSound "cto/wssdeath";
		DropItem "WolfClip";
	}

	States
	{
		// WOLF3D.EXE: stand, path, chase, pain and death are stock (the TC's); the attack is
		// its own (T_Shoot on the H frames)
		Missile:
			KWSS G 10 A_FaceTarget();
			KWSS H 10 Bright A_NaziShoot();
			KWSS I 5 A_FaceTarget();
			KWSS H 5 Bright A_NaziShoot();
			KWSS I 5 A_FaceTarget();
			KWSS H 5 Bright A_NaziShoot();
			KWSS I 5 A_FaceTarget();
			KWSS H 5 Bright A_NaziShoot();
			KWSS I 5 A_FaceTarget();
			Goto Chase;
	}
}

class CtoWaffenSSOfficer : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 200, 200, 200, 200;
		ClassicBase.ScoreAmount 1000;
		ClassicBase.BaseSprite "KWSO";
		Speed 4;
		SeeSound "cto/wssosight";
		AttackSound "cto/waffenfire";
		DeathSound "cto/wssodeath";
		DropItem "WolfClip";
	}

	States
	{
		// WOLF3D.EXE: stand, path, chase, pain and death are stock (the TC's); the attack is
		// its own (T_Shoot on the H frames)
		Missile:
			KWSO G 10 A_FaceTarget();
			KWSO H 10 Bright A_NaziShoot();
			KWSO I 5 A_FaceTarget();
			KWSO H 5 Bright A_NaziShoot();
			KWSO I 5 A_FaceTarget();
			KWSO H 5 Bright A_NaziShoot();
			KWSO I 5 A_FaceTarget();
			KWSO H 5 Bright A_NaziShoot();
			KWSO I 5 A_FaceTarget();
			Goto Chase;
	}
}

class CtoScientist : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 25, 25, 25, 25;
		ClassicBase.ScoreAmount 100;
		ClassicBase.BaseSprite "KSCI";
		Speed 4;
		SeeSound "cto/alarm";
		AttackSound "cto/nazifire";
		DeathSound "cto/scideath";
		DropItem "WolfClip";
	}

	States
	{
		// WOLF3D.EXE: stand, path, chase, pain and death are stock (the TC's); the attack is
		// its own (T_Shoot on the H frames)
		Missile:
			KSCI G 3 A_FaceTarget();
			KSCI H 10 Bright A_NaziShoot();
			KSCI I 5 A_FaceTarget();
			Goto Chase;
	}
}

// --- Per-game stock-type weapons & enemies using CTO's own sounds -----------
// Avoids overriding global TC sound names while playing CTO's digitized/AdLib sounds.

class CtoMachineGun : WolfMachineGun { Default { AttackSound "cto/machinegun"; Inventory.PickupSound "cto/getmachine"; } }
class CtoChaingun   : WolfChaingun   { Default { Weapon.AmmoGive 12; AttackSound "cto/gatling";    Inventory.PickupSound "cto/getgatling"; } }

class CtoGuard : Guard
{
	Default { ClassicBase.SkillHealth 25, 25, 25, 25; SeeSound "cto/halt"; AttackSound "cto/nazifire"; DeathSound "cto/death1"; }
}
class CtoOfficer : Officer
{
	Default { ClassicBase.SkillHealth 50, 50, 50, 50; SeeSound "cto/spion"; AttackSound "cto/nazifire"; DeathSound "cto/death2"; }
}
class CtoSS : SS
{
	Default { ClassicBase.SkillHealth 100, 100, 100, 100; SeeSound "cto/schutzad"; AttackSound "cto/ssfire"; DeathSound "cto/leben"; }
}
class CtoDog : Dog
{
	Default { ClassicBase.SkillHealth 1, 1, 1, 1; SeeSound "cto/dogbark"; DeathSound "cto/dogdeath"; }
}
class CtoMutant : Mutant
{
	Default { ClassicBase.SkillHealth 45, 55, 55, 65; AttackSound "cto/nazifire"; DeathSound "cto/death2"; }
}
class CtoHans : HansGrosse
{
	Default { ClassicBase.SkillHealth 850, 950, 1050, 1200; SeeSound "cto/gutentag"; AttackSound "cto/bossfire"; DeathSound "cto/mutti"; }
}
class CtoSchabbs : DrSchabbs
{
	Default { ClassicBase.SkillHealth 850, 950, 1550, 2400; SeeSound "cto/schabbssight"; AttackSound "cto/schabbsthrow"; DeathSound "cto/death2"; }
}
class CtoFakeHitler : FakeHitler
{
	Default { ClassicBase.SkillHealth 200, 300, 400, 500; SeeSound "cto/fakesight"; AttackSound "cto/flamethrower"; DeathSound "cto/death2"; }
}
class CtoHitler : HitlerMech
{
	Default { ClassicBase.SkillHealth 800, 950, 1050, 1200; SeeSound "cto/hitlersight"; AttackSound "cto/bossfire"; DeathSound "cto/death2"; }
}
class CtoGift : Giftmacher
{
	Default { ClassicBase.SkillHealth 850, 950, 1050, 1200; SeeSound "cto/giftsight"; AttackSound "cto/missilefire"; DeathSound "cto/death2"; }
}
class CtoGretel : GretelGrosse
{
	Default { ClassicBase.SkillHealth 850, 950, 1050, 1200; SeeSound "cto/gretelsight"; AttackSound "cto/bossfire"; DeathSound "cto/death2"; }
}
class CtoFatFace : Fettgesicht
{
	Default { ClassicBase.SkillHealth 850, 950, 1050, 1200; SeeSound "cto/fatsight"; AttackSound "cto/bossfire"; DeathSound "cto/death2"; }
}

// Tile 224: WOLF3D.EXE (totenkopfv12) keeps Wolf3D's SpawnGhosts for en_blinky but makes it
// a sniper: obclass 15, starthitpoints 100 on every skill, FL_SHOOTABLE, counted in the
// kill total. s_blinkychase1 stands (sprite 288) 30 tics, s_blinkychase2 (289) 10 tics with
// T_Shoot, round and round; it never moves and has no pain state. T_Shoot fires with the
// default NAZIFIRESND only once it sees the player, and a hit on class 15 takes 20 more.
// KillActor: 800 points, s_snidie1..5 (sprites 450..454, 11 tics each, no scream), and
// PlaceItemType(bo_25clip)
class CtoSniper : ClassicNazi
{
	Default
	{
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.ScoreAmount 800;
		Speed 0;
		PainChance 0;
		AttackSound "cto/nazifire";
		DeathSound "";
		DropItem "Cto25ClipBox";
	}

	void A_CtoSniperShoot()
	{
		Actor p = players[consoleplayer].mo;
		if (!p || p.health <= 0 || !CheckSight(p)) { return; }
		target = p;
		int before = p.health;
		A_NaziShoot();
		if (p.health > 0 && p.health < before) { p.DamageMobj(self, self, 20, 'None'); }
	}

	States
	{
		Spawn:
		See:
		Missile:
		Pain:
			GHO1 A 30;
			GHO1 B 10 A_CtoSniperShoot();
			Loop;
		Death:
			K017 G 11 A_DeathDrop();
			K017 HIJ 11;
			K017 K -1;
			Stop;
	}
}
