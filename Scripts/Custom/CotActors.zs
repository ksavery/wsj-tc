// Coming of the Storm (WSJ) full state-by-state port of Coming Of The Storm v2.pk3:decorate.
// Verified against decorate by tools/check_cot.py; all sprites reference VSWAP.COT (prefix C)
// and sounds reference SndInfo.COT.txt (7042 Hz digis + OPL2 AdLib SFX).

class CotSolidStatic : Actor { Default { Radius 24; Height 64; +SOLID; +DONTRIP; } }
class CotDecorStatic : Actor { Default { +NOINTERACTION; } }

// Wall-aligned flat billboards (+WALLSPRITE); *Horiz variants rotate 90 degrees.
class CotWallBillboard : Actor
{
	Default { Radius 24; Height 64; +SOLID; +DONTRIP; +WALLSPRITE; }
	// The TC spawns map things facing 270, which turned the gates edge-on along the corridor;
	// the original (xlat angles 0) stands them across it, facing east
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 0; }
}
class CotWallBillboardHoriz : CotWallBillboard
{
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 90; }
}
class CotPassBillboard : Actor
{
	Default { +NOINTERACTION; +WALLSPRITE; }
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 0; }
}
class CotPassBillboardHoriz : CotPassBillboard
{
	override void PostBeginPlay() { Super.PostBeginPlay(); Angle = 90; }
}

// --- Custom Ammo, Backpack & 1UP (decorate NewClip..NewOneUp) ---------------

class CotClipBox : WolfClip
{
	Default { Inventory.Amount 25; Inventory.PickupSound "cot/getammo"; Inventory.PickupMessage "Picked up an Ammo Box (+25)."; }
	States { Spawn: C017 T -1; Stop; }
}

class CotRifleAmmo : Ammo
{
	Default
	{
		Inventory.Amount 5;
		Inventory.MaxAmount 100;
		Ammo.BackpackAmount 10;
		Ammo.BackpackMaxAmount 200;
		Inventory.PickupSound "cot/getammo";
		Inventory.PickupMessage "Picked up 7.92mm Rounds (+5).";
	}
	States { Spawn: C017 U -1; Stop; }
}

class CotRifleBox : CotRifleAmmo
{
	Default { Inventory.Amount 25; Inventory.PickupMessage "Picked up a Box of 7.92mm Rounds (+25)."; }
	States { Spawn: C017 V -1; Stop; }
}

class CotRocketAmmo : Ammo
{
	Default
	{
		Inventory.Amount 1;
		Inventory.MaxAmount 10;
		Ammo.BackpackAmount 2;
		Ammo.BackpackMaxAmount 20;
		Inventory.PickupSound "cot/getammo";
		Inventory.PickupMessage "Picked up a Rocket (+1).";
	}
	States { Spawn: C017 W -1; Stop; }
}

class CotRocketBox : CotRocketAmmo
{
	Default { Inventory.Amount 10; Inventory.PickupMessage "Picked up a Crate of Rockets (+10)."; }
	States { Spawn: C017 X -1; Stop; }
}

class CotGasAmmo : Ammo
{
	Default
	{
		Inventory.Amount 10;
		Inventory.MaxAmount 75;
		Ammo.BackpackAmount 20;
		Ammo.BackpackMaxAmount 150;
		Inventory.PickupSound "cot/getammo";
		Inventory.PickupMessage "Picked up Gasoline (+10).";
	}
	States { Spawn: C017 Y -1; Stop; }
}

// CSTORM.EXE GetBonus type 21: the four maximums become 300 / 200 / 20 / 150 and it gives
// 25 bullets, 10 rifle rounds, 2 rockets and 10 gas (always picked up)
class CotBackpack : Inventory
{
	Default { Radius 20; Height 64; Inventory.PickupSound "cot/getammo"; Inventory.PickupMessage "Picked up a Backpack!"; }
	States { Spawn: C018 D -1; Stop; }

	override bool TryPickup(in out Actor toucher)
	{
		static const Class<Ammo> types[] = { "WolfClip", "CotRifleAmmo", "CotRocketAmmo", "CotGasAmmo" };
		static const int maxes[] = { 300, 200, 20, 150 };
		static const int gives[] = { 25, 10, 2, 10 };
		for (int i = 0; i < 4; i++)
		{
			let a = toucher.FindInventory(types[i]);
			if (!a) { toucher.GiveInventory(types[i], 0); a = toucher.FindInventory(types[i]); }
			if (!a) { continue; }
			a.MaxAmount = max(a.MaxAmount, maxes[i]);
			a.Amount = min(a.Amount + gives[i], a.MaxAmount);
		}
		GoAwayAndDie();
		return true;
	}
}

// GetBonus type 3: the puddle gives 2 health only at 20 or less (as CTO's)
class CotWater : Health
{
	Default { Radius 20; Height 64; Inventory.Amount 2; Inventory.MaxAmount 22; Inventory.PickupSound "cot/health1"; Inventory.PickupMessage "Drank some water (+2 Health)."; }
	States { Spawn: POL1 A -1; Stop; }
}

class CotOneUp : Life
{
	Default { Inventory.PickupSound "cot/bonus1up"; }
}

// --- Projectiles (decorate PlayerRocket, PlayerFireBall, FireBall2, HighRocket2, HighSmoke2, Lightning) ---

class CotHighSmoke : Actor
{
	Default { +NOINTERACTION; }
	States { Spawn: C035 STUV 4; Stop; }
}

class CotPlayerRocket : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 16;
		Damage 0;
		Projectile;
		+RIPPER
		SeeSound "cot/adlib085";
		DeathSound "cot/adlib086";
	}
	States
	{
		Spawn:
			C035 K 2 Bright A_SpawnItemEx("CotHighSmoke");
			Loop;
		Death:
			C035 W 0 Bright A_Explode(Random(150, 301), 128, XF_HURTSOURCE);
			C035 WXY 3 Bright;
			Stop;
	}
}

class CotPlayerFireBall : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 9;
		Damage 0;
		Projectile;
		+RIPPER
		SeeSound "cot/adlib069";
	}
	States
	{
		Spawn:
			C017 O 1 Bright;
		FlyLoop:
			C017 PO 3 Bright;
			Loop;
		Death:
			C017 Q 0 Bright A_Explode(Random(65, 80), 32, 0);
			C017 QRS 3 Bright;
			Stop;
	}
}

class CotFireBall : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 9;
		DamageFunction (Random(20, 35));
		Projectile;
		SeeSound "cot/adlib069";
	}
	States
	{
		Spawn:
			C017 O 1 Bright;
		FlyLoop:
			C017 PO 3 Bright;
			Loop;
		Death:
			C017 QRS 3 Bright;
			Stop;
	}
}

class CotHighRocket : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 14;
		DamageFunction (Random(30, 60));
		Projectile;
		SeeSound "cot/adlib085";
		DeathSound "cot/adlib086";
	}
	States
	{
		Spawn:
			C035 K 2 Bright A_SpawnItemEx("CotHighSmoke");
			Loop;
		Death:
			C035 WXY 3 Bright;
			Stop;
	}
}

class CotLightning : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 16;
		DamageFunction (Random(20, 51));
		Projectile;
		SeeSound "cot/adlib069";
	}
	States
	{
		Spawn:
			WB3P A 1 Bright;
		FlyLoop:
			WB3P BA 3 Bright;
			Loop;
	}
}

// --- Custom Weapons (decorate NewKnife..NewFlameThrower) --------------------

class CotWeaponBase : ClassicWeapon
{
	Default
	{
		Weapon.AmmoUse 1;
		+Weapon.NOAUTOFIRE
		+ClassicWeapon.NOREFIRE
		Inventory.PickupSound "cot/getmachine";
	}

	action void A_CotGunAttack(Sound snd, bool noRandom, double spread, int maxDmg)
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
		if (noRandom)
		{
			damage = maxDmg;
		}
		else
		{
			if (dist >= 4 && GameHandler.WolfRandom() / 12 < dist) { return; }
			damage = max(1, (GameHandler.WolfRandom() * maxDmg) / 255);
		}
		victim.DamageMobj(self, self, damage, 'BaseDamage', DMG_THRUSTLESS);
	}

	action void A_CotFireMissile(Class<Actor> proj, Sound snd)
	{
		A_StartSound(snd, CHAN_WEAPON);
		if (!invoker.DepleteAmmo(false, true)) { return; }
		A_AlertMonsters();
		SpawnPlayerMissile(proj, angle, 0, 0, -8, null, true, false);
	}

	action state A_CotReFire()
	{
		if (player && (player.cmd.buttons & BT_ATTACK) && invoker.CheckAmmo(PrimaryFire, false, true)) { return ResolveState("Hold"); }
		return null;
	}
}

class CotKnife : WolfKnife
{
	Default { Weapon.SlotNumber 1; AttackSound "cot/knife"; }
}
class CotPistol : WolfPistol
{
	Default { Weapon.SlotNumber 2; AttackSound "cot/pistol"; }
}
class CotMachineGun : WolfMachineGun
{
	Default { Weapon.SlotNumber 3; Weapon.AmmoGive 8; AttackSound "cot/machinegun"; Inventory.PickupSound "cot/getmachine"; } // GiveWeapon(2): 8 rounds
}
class CotGatlingGun : WolfChaingun
{
	Default { Weapon.SlotNumber 4; Weapon.AmmoGive 25; AttackSound "cot/bossfire"; Inventory.PickupSound "cot/getgatling"; } // GiveWeapon(5): 25 rounds
}

class CotRifle : CotWeaponBase
{
	Default
	{
		Tag "Mauser Rifle";
		Weapon.AmmoType "CotRifleAmmo";
		Weapon.AmmoGive 5;
		Weapon.SelectionOrder 1600;
		Weapon.SlotNumber 5;
		Inventory.PickupSound "cot/getmachine";
		Inventory.PickupMessage "Picked up the Mauser Rifle!";
	}
	States
	{
		Spawn: C017 Z -1; Stop;
		Select: CRIF A 1 A_Raise(); Loop;
		Deselect: CRIF A 1 A_Lower(); Loop;
		Ready: CRIF A 1 A_WeaponReady(); Loop;
		Fire:
			CRIF B 3;
			CRIF C 3 Bright;
			CRIF D 3 A_CotGunAttack("cot/rifle", true, 0.4, 75);
			CRIF E 3;
			Goto Ready;
	}
}

class CotSTG : CotWeaponBase
{
	Default
	{
		Tag "STG-44";
		Weapon.AmmoType "CotRifleAmmo";
		Weapon.AmmoGive 10;
		Weapon.SelectionOrder 1200;
		Weapon.SlotNumber 6;
		Inventory.PickupSound "cot/getmachine";
		Inventory.PickupMessage "Picked up the STG-44 Assault Rifle!";
	}
	States
	{
		Spawn: C018 A -1; Stop;
		Select: CSTG A 1 A_Raise(); Loop;
		Deselect: CSTG A 1 A_Lower(); Loop;
		Ready: CSTG A 1 A_WeaponReady(); Loop;
		Fire:
			CSTG B 3;
		Hold:
			CSTG C 3 Bright;
			CSTG D 3 A_CotGunAttack("cot/stg", false, 0.5, 75);
			CSTG E 3 A_CotReFire();
			Goto Ready;
	}
}

class CotRocketLauncher : CotWeaponBase
{
	Default
	{
		Tag "Rocket Launcher";
		Weapon.AmmoType "CotRocketAmmo";
		Weapon.AmmoGive 2; // GiveWeapon(6): 2 rockets
		Weapon.SelectionOrder 1500;
		Weapon.SlotNumber 7;
		Inventory.PickupSound "cot/getgatling";
		Inventory.PickupMessage "Picked up the Rocket Launcher!";
	}
	States
	{
		Spawn: C018 B -1; Stop;
		Select: CRLN A 1 A_Raise(); Loop;
		Deselect: CRLN A 1 A_Lower(); Loop;
		Ready: CRLN A 1 A_WeaponReady(); Loop;
		Fire:
			CRLN B 3;
			CRLN C 3 Bright;
			CRLN D 3 A_CotFireMissile("CotPlayerRocket", "cot/adlib085");
			CRLN E 3;
			Goto Ready;
	}
}

class CotFlameThrower : CotWeaponBase
{
	Default
	{
		Tag "Flamethrower";
		Weapon.AmmoType "CotGasAmmo";
		Weapon.AmmoGive 20; // GiveWeapon(7): 20 gas
		Weapon.SelectionOrder 1100;
		Weapon.SlotNumber 8;
		Inventory.PickupSound "cot/getgatling";
		Inventory.PickupMessage "Picked up the Flamethrower!";
	}
	States
	{
		Spawn: C018 C -1; Stop;
		Select: CFLM A 1 A_Raise(); Loop;
		Deselect: CFLM A 1 A_Lower(); Loop;
		Ready: CFLM A 1 A_WeaponReady(); Loop;
		Fire:
			CFLM B 3;
		Hold:
			CFLM C 3 Bright;
			CFLM D 2 A_CotFireMissile("CotPlayerFireBall", "cot/adlib069");
			CFLM E 2 A_CotReFire();
			Goto Ready;
	}
}

// --- Vertical & Horizontal Billboards (+WALLSPRITE) -------------------------

class CotWeb                : CotPassBillboard      { States { Spawn: C034 A -1; Stop; } }
class CotWebHoriz           : CotPassBillboardHoriz { States { Spawn: C034 A -1; Stop; } }
class CotGateLockLeft       : CotWallBillboard      { States { Spawn: C034 B -1; Stop; } }
class CotGateLockLeftHoriz  : CotWallBillboardHoriz { States { Spawn: C034 B -1; Stop; } }
class CotGateLockRight      : CotWallBillboard      { States { Spawn: C034 D -1; Stop; } }
class CotGateLockRightHoriz : CotWallBillboardHoriz { States { Spawn: C034 D -1; Stop; } }
class CotGate               : CotWallBillboard      { States { Spawn: C034 E -1; Stop; } }
class CotGateHoriz          : CotWallBillboardHoriz { States { Spawn: C034 E -1; Stop; } }
class CotRack               : CotWallBillboard      { States { Spawn: POT2 A -1; Stop; } }
class CotRackHoriz          : CotWallBillboardHoriz { States { Spawn: POT2 A -1; Stop; } }
class CotVine               : CotPassBillboard      { States { Spawn: STOV A -1; Stop; } }
class CotVineHoriz          : CotPassBillboardHoriz { States { Spawn: STOV A -1; Stop; } }
class CotUtils1             : CotPassBillboard      { States { Spawn: TAB2 A -1; Stop; } }
class CotUtils1Horiz        : CotPassBillboardHoriz { States { Spawn: TAB2 A -1; Stop; } }
class CotUtils2             : CotPassBillboard      { States { Spawn: POB5 A -1; Stop; } }
class CotUtils2Horiz        : CotPassBillboardHoriz { States { Spawn: POB5 A -1; Stop; } }

// --- Stock Static Replacements (+DONTRIP) & Custom Statics/Lights/Corpses ---

class CotYellowBarrel    : CotSolidStatic { States { Spawn: HLTH A -1; Stop; } }
class CotGreenBarrelX    : OilDrum        { Default { +DONTRIP; } }
class CotTableWithChairsX: TableandChairs { Default { +DONTRIP; } }
class CotFloorLampX      : FloorLamp      { Default { +DONTRIP; } }
class CotHangedManX      : HangingSkeleton{ Default { +DONTRIP; } }
class CotWhitePillarX    : StoneColumn    { Default { +DONTRIP; } }
class CotGreenPlantX     : Plant          { Default { +DONTRIP; } }
class CotSinkX           : Sink           { Default { +DONTRIP; } }
class CotBrownPlantX     : PlantinVase    { Default { +DONTRIP; } }
class CotVaseX           : Vase           { Default { +DONTRIP; } }
class CotBareTableX      : Table          { Default { +DONTRIP; } }
class CotSuitOfArmorX    : SuitofArmor    { Default { +DONTRIP; } }
class CotHangingCageX    : Cage           { Default { +DONTRIP; } }
class CotSkeletonCageX   : Cage           { Default { +DONTRIP; } }
class CotBunkBedX        : Bed            { Default { +DONTRIP; } }
class CotBarrelX         : OilDrum        { Default { +DONTRIP; } }
class CotWellX           : WellwithWater  { Default { +DONTRIP; } }
class CotEmptyWellX      : DryWell        { Default { +DONTRIP; } }
class CotFlagX           : NaziFlag       { Default { +DONTRIP; } }
class CotStoveX          : Stove          { Default { +DONTRIP; } }

class CotHorsemanStatue  : CotSolidStatic { States { Spawn: C034 C -1; Stop; } }
class CotToilet          : CotSolidStatic { States { Spawn: C034 F -1; Stop; } }
class CotOfficeDesk      : CotSolidStatic { States { Spawn: C034 G -1; Stop; } }
class CotLightBulb       : CotDecorStatic { States { Spawn: C034 H -1; Stop; } }
class CotRedLamp         : CotDecorStatic { States { Spawn: C034 I -1; Stop; } }
class CotTorch1          : CotSolidStatic { States { Spawn: C034 JKLM 5 Bright; Loop; } }
class CotTorch2          : CotSolidStatic { States { Spawn: C034 NOPQ 5 Bright; Loop; } }
class CotHospBed         : CotSolidStatic { States { Spawn: C034 R -1; Stop; } }
class CotHospBedCorps    : CotSolidStatic { States { Spawn: C034 S -1; Stop; } }
class CotHospBedBlud     : CotSolidStatic { States { Spawn: C034 T -1; Stop; } }
class CotHospBedMut      : CotSolidStatic { States { Spawn: C034 U -1; Stop; } }
class CotAcidPool        : CotDecorStatic { States { Spawn: C034 VW 8 Bright; Loop; } }
class CotTestTube        : CotSolidStatic { States { Spawn: C034 Z 8; C035 A 8; Loop; } }
class CotTeslaCoil       : CotSolidStatic { States { Spawn: C035 DE 6 Bright; Loop; } }
class CotMutSleep        : CotSolidStatic { States { Spawn: C035 H -1; Stop; } }
class CotMutFree         : CotSolidStatic { States { Spawn: C035 I -1; Stop; } }
class CotMut2Sleep       : CotSolidStatic { States { Spawn: C035 J -1; Stop; } }
class CotPortalBall      : CotDecorStatic { States { Spawn: C035 Z 6 Bright; C036 A 6 Bright; Loop; } }
class CotCandles         : CotDecorStatic { States { Spawn: C036 DEFG 6 Bright; Loop; } }
class CotCandlesOff      : CotDecorStatic { States { Spawn: C036 H -1; Stop; } }
class CotSwastImpStt     : CotSolidStatic { States { Spawn: C036 I -1; Stop; } }
class CotPillar1         : CotSolidStatic { States { Spawn: C036 J -1; Stop; } }
class CotPillar2         : CotSolidStatic { States { Spawn: C036 K -1; Stop; } }
class CotBloodyCage3     : CotSolidStatic { States { Spawn: C036 L -1; Stop; } }
class CotBonesCage4      : CotSolidStatic { States { Spawn: C036 M -1; Stop; } }
class CotSkullPole       : CotSolidStatic { States { Spawn: C036 N -1; Stop; } }
class CotCowSkullPole    : CotSolidStatic { States { Spawn: C036 O -1; Stop; } }
class CotHangedVictim    : CotSolidStatic { States { Spawn: C036 PQRS 8; Loop; } }
class CotCandelabra      : CotSolidStatic { States { Spawn: C036 T -1 Bright; Stop; } }

// Dead enemy corpses (xlat 472..481)
class CotDeadGuard       : CotDecorStatic { States { Spawn: WBRN F -1; Stop; } }
class CotDeadDog         : CotDecorStatic { States { Spawn: WDOG G -1; Stop; } }
class CotDeadSS          : CotDecorStatic { States { Spawn: WBLU I -1; Stop; } }
class CotDeadMutant      : CotDecorStatic { States { Spawn: WMUT P -1; Stop; } }
class CotDeadOfficer     : CotDecorStatic { States { Spawn: GHO2 A -1; Stop; } }
class CotDeadWaffenSS    : CotDecorStatic { States { Spawn: CWRM K -1; Stop; } }
class CotDeadScientist   : CotDecorStatic { States { Spawn: CSCI K -1; Stop; } }
class CotDeadMeleeMutant : CotDecorStatic { States { Spawn: CMLM K -1; Stop; } }

// EnemyAlerter (xlat 102) & ambient markers (xlat 666..674)
class CotEnemyAlerter : Actor
{
	Default { Radius 32; Height 64; +NOBLOCKMAP; +NOGRAVITY; }
	States
	{
		Spawn:
			TNT1 A 4 A_Look();
			Loop;
		See:
			TNT1 A 4 A_JumpIfCloser(64, "Alert");
			Loop;
		Alert:
			TNT1 A 1 A_AlertMonsters();
			TNT1 A -1;
			Stop;
	}
}
class CotAmbientMarker : CotDecorStatic { States { Spawn: TNT1 A -1; Stop; } }

// Ghosts (xlat 224..227, decorate Blinky2..Clyde2)

// Stock-override enemies with COT sounds (decorate Guard2..WolfensteinSS2)
class CotGuard   : Guard   { Default { ClassicBase.SkillHealth 25, 25, 25, 25; SeeSound "cot/guardsight"; AttackSound "cot/pistol"; DeathSound "cot/guarddeath1"; +DONTRIP; } }
class CotDog     : Dog     { Default { ClassicBase.SkillHealth 1, 1, 1, 1; SeeSound "cot/dogsight"; DeathSound "cot/dogdeath"; +DONTRIP; } }
class CotMutant  : Mutant  { Default { ClassicBase.SkillHealth 45, 55, 55, 65; AttackSound "cot/pistol"; DeathSound "cot/mutantdeath"; +DONTRIP; } }
class CotOfficer : Officer { Default { ClassicBase.SkillHealth 50, 50, 50, 50; SeeSound "cot/officersight"; AttackSound "cot/pistol"; DeathSound "cot/officerdeath"; +DONTRIP; } }
class CotSS      : SS { Default { ClassicBase.SkillHealth 100, 100, 100, 100; SeeSound "cot/sssight"; AttackSound "cot/machinegun"; DeathSound "cot/ssdeath"; +DONTRIP; } }


// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor SSOfficer
// CSTORM.EXE enemy type 9: the stock officer states (SpawnStand/SpawnPatrol), its art at sprite
// 472 (DrawScaleds adds spriteadd 234 for its object class), starthitpoints 75/75/75/75
class CotSSOfficer : Officer
{
	Default
	{
		ClassicBase.ScoreAmount 800;
		SeeSound "cot/ssosight";
		AttackSound "cot/pistol";
		DeathSound "cot/ssodeath";
		DropItem "WolfClip";
		ClassicBase.SkillHealth 75, 75, 75, 75;
		ClassicBase.BaseSprite "CSSO";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor EliteSS
// CSTORM.EXE enemy type 10: the stock ss states (SpawnStand/SpawnPatrol), its art at sprite
// 522 (DrawScaleds adds spriteadd 384 for its object class), starthitpoints 100/100/100/100
class CotEliteSS : SS
{
	Default
	{
		ClassicBase.ScoreAmount 500;
		SeeSound "cot/elsssight";
		AttackSound "cot/machinegun";
		DeathSound "cot/elssdeath";
		DropItem "CotMachineGun";
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.BaseSprite "CELS";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Wehrmacht
// CSTORM.EXE enemy type 11: the stock ss states (SpawnStand/SpawnPatrol), its art at sprite
// 571 (DrawScaleds adds spriteadd 433 for its object class), starthitpoints 200/200/200/200
class CotWehrmacht : SS
{
	Default
	{
		ClassicBase.ScoreAmount 800;
		SeeSound "cot/wrmsight";
		AttackSound "cot/stg";
		DeathSound "cot/wrmdeath";
		DropItem "CotSTG";
		ClassicBase.SkillHealth 200, 200, 200, 200;
		ClassicBase.BaseSprite "CWRM";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor EliteWehrmacht
// CSTORM.EXE enemy type 12: the stock ss states (SpawnStand/SpawnPatrol), its art at sprite
// 620 (DrawScaleds adds spriteadd 482 for its object class), starthitpoints 200/200/200/200
class CotEliteWehrmacht : SS
{
	Default
	{
		ClassicBase.ScoreAmount 1000;
		SeeSound "cot/elwrsight";
		AttackSound "cot/stg";
		DeathSound "cot/elwrdeath";
		DropItem "CotSTG";
		ClassicBase.SkillHealth 200, 200, 200, 200;
		ClassicBase.BaseSprite "CELW";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Scientist2
// CSTORM.EXE enemy type 13: the stock officer states (SpawnStand/SpawnPatrol), its art at sprite
// 669 (DrawScaleds adds spriteadd 431 for its object class), starthitpoints 25/25/25/25
class CotScientist : Officer
{
	Default
	{
		ClassicBase.ScoreAmount 600;
		SeeSound "cot/scisight";
		AttackSound "cot/pistol";
		DeathSound "cot/scideath";
		DropItem "WolfClip";
		ClassicBase.SkillHealth 25, 25, 25, 25;
		ClassicBase.BaseSprite "CSCI";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Doctor
// CSTORM.EXE enemy type 14: the stock guard states (SpawnStand/SpawnPatrol), its art at sprite
// 719 (DrawScaleds adds spriteadd 669 for its object class), starthitpoints 50/50/50/50
class CotDoctor : Guard
{
	Default
	{
		ClassicBase.ScoreAmount 900;
		SeeSound "cot/doctsight";
		DeathSound "cot/doctdeath";
		ClassicBase.SkillHealth 50, 50, 50, 50;
		ClassicBase.BaseSprite "CDCT";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor MeleeMutant
// CSTORM.EXE enemy type 15: the stock mutant states (SpawnStand/SpawnPatrol), its art at sprite
// 768 (DrawScaleds adds spriteadd 581 for its object class), starthitpoints 45/55/55/65
class CotMeleeMutant : Mutant
{
	Default
	{
		ClassicBase.ScoreAmount 700;
		Speed 5.859;
		AttackSound "cot/knife";
		DeathSound "cot/meleemutantdeath";
		ClassicBase.SkillHealth 45, 55, 55, 65;
		ClassicBase.BaseSprite "CMLM";
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor SuperMutant
class CotSuperMutant : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 400, 450, 500, 550; // CSTORM.EXE starthitpoints type 16
		ClassicBase.ScoreAmount 2000;
		ClassicBase.BaseSprite "CSMN";
		Speed 3;
		AttackSound "cot/stg";
		DeathSound "cot/supermutantdeath";
		DropItem "CotClipBox";
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			CSMN A 4 A_Look();
			Loop;
		Path:
			CSMN AAAAAAAAAA 1 A_NaziChase();
			CSMN A 2;
			CSMN BBBBBBBB 1 A_NaziChase();
			CSMN CCCCCCCCCC 1 A_NaziChase();
			CSMN C 2;
			CSMN DDDDDDDD 1 A_NaziChase();
			Loop;
		See:
		Chase:
			CSMN AAAAA 1 A_NaziChase();
			CSMN A 1;
			CSMN BBBB 1 A_NaziChase();
			CSMN CCCCC 1 A_NaziChase();
			CSMN C 2;
			CSMN DDDD 1 A_NaziChase();
			Loop;
		Missile:
			CSMN E 20 A_FaceTarget();
			CSMN F 5 Bright A_NaziShoot(0.6);
			CSMN G 5 A_FaceTarget();
			CSMN F 5 Bright A_NaziShoot(0.6);
			CSMN G 5 A_FaceTarget();
			CSMN F 5 Bright A_NaziShoot(0.6);
			CSMN G 5 A_FaceTarget();
			CSMN F 5 Bright A_NaziShoot(0.6);
			Goto Chase;
		Death:
			CSMN H 7 A_NoBlocking();
			CSMN I 8 A_Scream();
			CSMN J 7;
			CSMN K -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Sniper
class CotSniper : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 80, 80, 80, 80;
		ClassicBase.ScoreAmount 800;
		ClassicBase.BaseSprite "CSNP";
		Speed 0;
		AttackSound "cot/rifle";
		DeathSound "cot/guarddeath1";
		DropItem "CotRifle";
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			CSNP A 4 A_Look();
			Loop;
		See:
		Chase:
			CSNP AAAAAAAAAA 1 A_NaziChase();
			Loop;
		Missile:
			CSNP A 10 A_FaceTarget();
			CSNP B 5 Bright A_NaziShoot(0.3);
			CSNP A 50 A_FaceTarget();
			Goto Chase;
		Death:
			CSNP C 7 A_NoBlocking();
			CSNP D 8 A_Scream();
			CSNP EF 7;
			CSNP G -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Enforcer
class CotEnforcer : HansGrosse
{
	Default
	{
		AttackSound "cot/bossfire";
		+DONTRIP
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Ubermutant2
class CotUbermutant : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		ClassicBase.ScoreAmount 5000;
		ClassicBase.BaseSprite "CUBR";
		Speed 5.859;
		AttackSound "cot/bossfire";
		DeathSound "cot/ubermutantdeath";
		DropItem "YellowKey";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			WBO4 A 4 A_Look();
			Loop;
		See:
		Chase:
			WBO4 AAAAA 1 A_NaziChase();
			WBO4 A 1;
			WBO4 BBBB 1 A_NaziChase();
			WBO4 CCCCC 1 A_NaziChase();
			WBO4 C 2;
			WBO4 DDDD 1 A_NaziChase();
			Loop;
		Missile:
			WBO4 E 15 A_FaceTarget();
			WBO4 F 5 Bright A_FaceTarget();
			WBO4 GFGFGE 5 Bright A_NaziShoot(1.0);
			Goto Chase;
		Death:
			WBO4 A 1 A_NoBlocking();
			WBO4 A 52 A_Scream();
			WBO4 KHI 7;
			WBO4 J -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Colonel
class CotColonel : Giftmacher
{
	Default
	{
		DropItem "BlueKey";
		+DONTRIP
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor OneEyed
class CotOneEyed : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1550, 2400;
		ClassicBase.ScoreAmount 5000;
		ClassicBase.BaseSprite "CONY";
		Speed 3;
		SeeSound "cot/oneeyedsight";
		AttackSound "cot/adlib069";
		DeathSound "cot/oneeyeddeath";
		DropItem "BlueKey";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			WBO3 A 4 A_Look();
			Loop;
		See:
		Chase:
			WBO3 AAAAA 1 A_NaziChase();
			WBO3 A 1;
			WBO3 BBBB 1 A_NaziChase();
			WBO3 CCCCC 1 A_NaziChase();
			WBO3 C 2;
			WBO3 DDDD 1 A_NaziChase();
			Loop;
		Missile:
			WBO3 E 15 A_FaceTarget();
			WBO3 F 5 Bright A_FaceTarget();
			WBO3 F 0 Bright A_FaceTarget();
			WBO3 FFFFFFFF 4 Bright A_SpawnProjectile("CotFireBall", 32, 0, 0, CMF_AIMOFFSET);
			Goto Chase;
		Death:
			WBO3 A 1 A_NoBlocking();
			WBO3 A 52 A_Scream();
			WBO3 HIJ 7;
			WBO3 K -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Archpriest
class CotArchpriest : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1550, 2400;
		ClassicBase.ScoreAmount 5000;
		ClassicBase.BaseSprite "CMK1";
		Speed 3;
		SeeSound "cot/monk1sight";
		DeathSound "cot/monk1death";
		DropItem "YellowKey";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			WHGT A 4 A_Look();
			Loop;
		See:
		Chase:
			WHGT AAAAA 1 A_NaziChase();
			WHGT A 1;
			WHGT BBBB 1 A_NaziChase();
			WHGT AAAAA 1 A_NaziChase();
			WHGT A 2;
			WHGT BBBB 1 A_NaziChase();
			Loop;
		Missile:
			WHGT CD 4 Bright A_FaceTarget();
			// SPR_FAKE_SHOOT (325) each shot, as stock s_fakeshoot1-9 (326 is the fireball sprite)
			WHGT EEEE 4 Bright A_SpawnProjectile("CotLightning", 32, 0, 0, CMF_AIMOFFSET);
			Goto Chase;
		Death:
			BAL3 B 5 A_NoBlocking();
			WHGT F 5 A_Scream();
			WHGT GH 5;
			WHGT I -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Priest
class CotPriest : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 250, 300, 350, 400;
		ClassicBase.ScoreAmount 2000;
		ClassicBase.BaseSprite "CMK2";
		Speed 3;
		SeeSound "cot/monk2sight";
		DeathSound "cot/monk2death";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			CMK2 A 4 A_Look();
			Loop;
		See:
		Chase:
			CMK2 AAAAA 1 A_NaziChase();
			CMK2 A 1;
			CMK2 BBBB 1 A_NaziChase();
			CMK2 AAAAA 1 A_NaziChase();
			CMK2 A 2;
			CMK2 BBBB 1 A_NaziChase();
			Loop;
		Missile:
			CMK2 CD 4 Bright A_FaceTarget();
			CMK2 EFEFEFEF 4 Bright A_SpawnProjectile("CotFireBall", 32, 0, 0, CMF_AIMOFFSET);
			Goto Chase;
		Death:
			CMK2 G 5 A_NoBlocking();
			CMK2 H 5 A_Scream();
			CMK2 IJ 5;
			CMK2 K -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor HitscanPriest
class CotHitscanPriest : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 250, 300, 350, 400;
		ClassicBase.ScoreAmount 2000;
		ClassicBase.BaseSprite "CMK2";
		Speed 3;
		SeeSound "cot/monk2sight";
		AttackSound "cot/adlib069";
		DeathSound "cot/monk2death";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			CMK2 A 4 A_Look();
			Loop;
		See:
		Chase:
			CMK2 AAAAA 1 A_NaziChase();
			CMK2 A 1;
			CMK2 BBBB 1 A_NaziChase();
			CMK2 AAAAA 1 A_NaziChase();
			CMK2 A 2;
			CMK2 BBBB 1 A_NaziChase();
			Loop;
		Missile:
			CMK2 CD 10 Bright A_FaceTarget();
			CMK2 EFEF 10 Bright A_NaziShoot(1.0);
			Goto Chase;
		Death:
			CMK2 G 5 A_NoBlocking();
			CMK2 H 5 A_Scream();
			CMK2 IJ 5;
			CMK2 K -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Spectre2
class CotSpectre : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 5, 10, 15, 25;
		ClassicBase.ScoreAmount 200;
		ClassicBase.BaseSprite "CSPT";
		Speed 1.563;
		SeeSound "cot/ghostsight";
		DeathSound "cot/ghostsight";
		+AMBUSH
		+DONTRIP
		RenderStyle "Translucent";
		Alpha 0.65;
	}
	States
	{
		Spawn:
		Spawn.Stand:
			CSPT ABCD 5 A_Look();
			Loop;
		See:
		Chase:
			CSPT AAAAA 1 A_NaziChase();
			CSPT BBBBB 1 A_NaziChase();
			CSPT CCCCC 1 A_NaziChase();
			CSPT DDDDD 1 A_NaziChase();
			Loop;
		Death:
			CSPT E 5 A_NoBlocking();
			CSPT FG 5;
			CSPT H 155;
			CSPT H 5 A_Stop();
			Wait;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor TotMutArmd
class CotTotMutArmd : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 1250, 1350, 1450, 1600;
		ClassicBase.ScoreAmount 5000;
		ClassicBase.BaseSprite "CTSK";
		Speed 4;
		AttackSound "cot/bossfire";
		DeathSound "cot/totenfire";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			WBO5 A 4 A_Look();
			Loop;
		See:
		Chase:
			WBO5 AAAAA 1 A_NaziChase();
			WBO5 A 1;
			WBO5 BBBB 1 A_NaziChase();
			WBO5 CCCCC 1 A_NaziChase();
			WBO5 C 2;
			WBO5 DDDD 1 A_NaziChase();
			Loop;
		Missile:
			WBO5 E 15 A_FaceTarget();
			WBO5 F 5 Bright A_FaceTarget();
			WBO5 H 0 Bright A_NaziShoot(1.0);
			WBO5 H 5 Bright A_SpawnProjectile("CotHighRocket", 32, 0, 4, CMF_AIMOFFSET);
			WBO5 G 5 Bright A_NaziShoot(1.0);
			WBO5 H 0 Bright A_NaziShoot(1.0);
			WBO5 H 5 Bright A_SpawnProjectile("CotHighRocket", 32, 0, -4, CMF_AIMOFFSET);
			WBO5 H 0 Bright A_NaziShoot(1.0);
			Goto Chase;
		Death:
			WBO5 I 5 A_NoBlocking();
			WBO5 J 5 A_Scream();
			WBO5 K 5;
			WBO5 L -1 A_SpawnItemEx("CotTotenMutant", 0, 0, 0, 0, 0, 0, 0, SXF_TRANSFERPOINTERS | SXF_NOCHECKPOSITION);
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor TotenMutant
class CotTotenMutant : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		ClassicBase.ScoreAmount 5000;
		ClassicBase.BaseSprite "CTMT";
		Speed 3;
		AttackSound "cot/bossfire";
		DeathSound "cot/totenmutantdeath";
		DropItem "BlueKey";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
		See:
		Chase:
			WHR1 AAAAA 1 A_NaziChase();
			WHR1 A 1;
			WHR1 BBBB 1 A_NaziChase();
			WHR1 CCCCC 1 A_NaziChase();
			WHR1 C 2;
			WHR1 DDDD 1 A_NaziChase();
			Loop;
		Missile:
			WHR1 E 15 A_FaceTarget();
			WHR1 F 5 A_FaceTarget();
			WHR1 G 0 Bright A_SpawnProjectile("CotFireBall", 32, 0, 4, CMF_AIMOFFSET);
			WHR1 G 5 Bright A_NaziShoot(0.667);
			WHR1 F 0 Bright A_SpawnProjectile("CotFireBall", 32, 0, 2, CMF_AIMOFFSET);
			WHR1 F 5 Bright A_NaziShoot(0.667);
			WHR1 G 0 Bright A_SpawnProjectile("CotFireBall", 32, 0, -4, CMF_AIMOFFSET);
			WHR1 G 5 Bright A_NaziShoot(0.667);
			WHR1 F 0 Bright A_SpawnProjectile("CotFireBall", 32, 0, 4, CMF_AIMOFFSET);
			WHR1 F 5 Bright A_NaziShoot(0.667);
			WHR1 G 0 Bright A_SpawnProjectile("CotFireBall", 32, 0, -2, CMF_AIMOFFSET);
			WHR1 G 5 Bright A_NaziShoot(0.667);
			WHR1 E 0 Bright A_SpawnProjectile("CotFireBall", 32, 0, -4, CMF_AIMOFFSET);
			WHR1 E 5 Bright A_NaziShoot(0.667);
			Goto Chase;
		Death:
			WHR1 A 1 A_NoBlocking();
			WHR1 A 52 A_Scream();
			WHR1 KHI 7;
			WHR1 J -1;
			Stop;
	}
}

// Ported state-by-state from Coming Of The Storm v2.pk3:decorate actor Devil
class CotDevil : WolfModEnemy
{
	Default
	{
		ClassicBase.SkillHealth 1450, 1550, 1650, 2000;
		ClassicBase.ScoreAmount 5000;
		ClassicBase.BaseSprite "CDEV";
		Speed 3;
		SeeSound "cot/devilsight";
		DeathSound "cot/devildeath";
		DropItem "YellowKey";
		+AMBUSH
		+DONTRIP
	}
	States
	{
		Spawn:
		Spawn.Stand:
			WHR2 A 4 A_Look();
			Loop;
		See:
		Chase:
			TNT1 AAAAA 1 A_NaziChase();
			WHR2 O 1;
			TNT1 AAAA 1 A_NaziChase();
			TNT1 AAAAA 1 A_NaziChase();
			WHR2 O 2;
			TNT1 AAAA 1 A_NaziChase();
			Loop;
		Missile:
			WHR2 G 5 A_FaceTarget();
			WHR2 H 10 A_FaceTarget();
			WHR2 G 5 A_SpawnProjectile("CotLightning", 32, 0, 0, CMF_AIMOFFSET);
			WHR2 G 0 A_Jump(127, "See");
			WHR2 G 5 A_FaceTarget();
			WHR2 H 10 A_FaceTarget();
			WHR2 G 5 A_SpawnProjectile("CotLightning", 32, 0, 0, CMF_AIMOFFSET);
			WHR2 G 0 A_Jump(127, "See");
			WHR2 G 5 A_FaceTarget();
			WHR2 H 10 A_FaceTarget();
			WHR2 G 5 A_SpawnProjectile("CotLightning", 32, 0, 0, CMF_AIMOFFSET);
			WHR2 K 20;
			WHR2 L 20 A_StartSound("cot/pistol", CHAN_VOICE);
			WHR2 K 20;
			WHR2 L 20 A_StartSound("cot/pistol", CHAN_VOICE);
			WHR2 K 20;
			WHR2 L 20 A_StartSound("cot/pistol", CHAN_VOICE);
			WHR2 K 20;
			WHR2 K 0 A_StartSound("cot/pistol", CHAN_VOICE);
			Goto Chase;
		Death:
			WHR2 A 0 A_Explode(128, 16384, 0, false, 16384, 0, 0, "BulletPuff", 'GhostKiller');
			WHR2 A 1 A_NoBlocking();
			WHR2 A 52 A_Scream();
			WHR2 JKLMNO 5;
			TNT1 A -1;
			Stop;
	}
}

// Enemy base sprites (ClassicBase.BaseSprite) the engine only knows once a state uses them
// (as the TC's own ClassicBase SpriteList); without this those enemies had no sprite
class CotSpriteList : Actor
{
	States
	{
		SpriteList:
			CDCT A 0;
			CDEV A 0;
			CELS A 0;
			CELW A 0;
			CMK1 A 0;
			CMK2 A 0;
			CMLM A 0;
			CONY A 0;
			CSCI A 0;
			CSMN A 0;
			CSNP A 0;
			CSPT A 0;
			CSSO A 0;
			CTMT A 0;
			CTSK A 0;
			CUBR A 0;
			CWRM A 0;
		Stop;
	}
}
