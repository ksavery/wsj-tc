// Castle Totenkopf SDL (WSJ / Wolf4SDL) weapons, ammo, armor, regeneration & Flak Gun assembly.
// Ground truth from totenkopf/TotenkopfSDLSourceCode.zip (wl_agent.cpp, wl_act2.cpp, wl_play.cpp)
// and compiled sprite indices from totenkopf/Wolf4SDL.exe (_weaponscale @ 0x43f6d0, _statinfo @ 0x43d250).

// --- Ammo types (maxammo[]: bullet 200, rifle 100, flame 200, chaingun 400, rocket 20, flak 200) ---

class CtkRifleAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 5;
		Inventory.MaxAmount 100;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 100;
		Inventory.Icon "A017S0";
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Rifle Rounds";
	}
	States { Spawn: A017 S -1; Stop; }
}

class CtkRifleRoundsBox : CtkRifleAmmo
{
	Default
	{
		Inventory.Amount 30;
		Inventory.PickupMessage "Box of Rifle Rounds";
	}
	States { Spawn: A017 T -1; Stop; }
}

class CtkClipBox : WolfClip
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 32;
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Submachine Gun Clip";
	}
	States { Spawn: A017 U -1; Stop; }
}

class CtkFlameAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 40;
		Inventory.MaxAmount 200;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 200;
		Inventory.Icon "A018J0";
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Fuel Tank";
	}
	States { Spawn: A018 J -1; Stop; }
}

class CtkChaingunAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 80;
		Inventory.MaxAmount 400;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 400;
		Inventory.Icon "A018L0";
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Ammo Belt";
	}
	States { Spawn: A018 L -1; Stop; }
}

class CtkRocketAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 1;
		Inventory.MaxAmount 20;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 20;
		Inventory.Icon "A018N0";
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Rocket";
	}
	States { Spawn: A018 N -1; Stop; }
}

class CtkFlakAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 20;
		Inventory.MaxAmount 200;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 200;
		Inventory.Icon "A019D0";
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Box of Flak Shells";
	}
	States { Spawn: A019 D -1; Stop; }
}

// --- Armor, Power Armor & Healing Orb (wl_agent.cpp TakeSpecialDamage & GetBonus) ---

class CtkArmorPoints : Inventory
{
	Default { +Inventory.UNDROPPABLE; +Inventory.UNTOSSABLE; Inventory.MaxAmount 200; }
}

class CtkRegenArmorFlag : Inventory
{
	Default { +Inventory.UNDROPPABLE; +Inventory.UNTOSSABLE; Inventory.MaxAmount 1; }
}

class CtkRegenHealthFlag : Inventory
{
	Default { +Inventory.UNDROPPABLE; +Inventory.UNTOSSABLE; Inventory.MaxAmount 1; }
}

class CtkFlakPartCount : Inventory
{
	Default { +Inventory.UNDROPPABLE; +Inventory.UNTOSSABLE; Inventory.MaxAmount 3; }
}

// Exact CTK TakeSpecialDamage armor reduction:
// damagepoints = points / ((100 + armor) / 50); armor -= (points / 2) + 1;
class CtkArmorHandler : Inventory
{
	Default { +Inventory.UNDROPPABLE; +Inventory.UNTOSSABLE; Inventory.MaxAmount 1; }

	override void ModifyDamage(int damage, Name damageType, out int newdamage, bool passive, Actor inflictor, Actor source, int flags)
	{
		if (!passive || !Owner || damage <= 0) { return; }
		int arm = Owner.CountInv("CtkArmorPoints");
		if (arm <= 0) { return; }
		int div = (100 + arm) / 50;
		if (div < 1) { div = 1; }
		newdamage = damage / div;
		int loss = (damage / 2) + 1;
		Owner.TakeInventory("CtkArmorPoints", loss);
	}
}

class CtkHelmet : Inventory
{
	Default
	{
		Radius 20; Height 64;
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Helmet";
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || toucher.CountInv("CtkArmorPoints") >= 100) { return false; }
		int cur = toucher.CountInv("CtkArmorPoints");
		int add = min(25, 100 - cur);
		if (add > 0) { toucher.GiveInventory("CtkArmorPoints", add); }
		GoAwayAndDie();
		return true;
	}
	States { Spawn: A018 O -1; Stop; }
}

// Mounted MG42 (bo_mg42_mounted, tile 11; MG42 crews leave one where they die): a solid
// object that is used, not picked up (TotenkopfSDL wl_agent.cpp Cmd_Use /
// EnterMountedWeapon / ExitMountedWeapon). Use puts the player on its tile behind the gun
// ("You now control the MG42!"), unable to walk or switch weapons; Use again steps back off.
class CtkMountedMG42Pickup : Actor
{
	Actor gunner;
	Default { Radius 32; Height 56; +SOLID; +USESPECIAL; }
	override bool Used(Actor user)
	{
		if (!user || !user.player || gunner) { return false; }
		CtkMountState.Mount(PlayerPawn(user), self);
		return true;
	}
	override void Tick()
	{
		Super.Tick();
		if (gunner && (gunner.bDestroyed || gunner.health <= 0)) { gunner = null; }
		bSolid = !gunner;
	}
	States { Spawn: A018 S -1; Stop; }
}

class CtkMountState : Inventory
{
	Actor gun;
	Vector3 backpos;
	Weapon prevweapon;
	double prevspeed;
	int mounttime;
	Default { +INVENTORY.UNTOSSABLE; }

	static void Mount(PlayerPawn p, Actor gun)
	{
		if (!p || !gun) { return; }
		let m = CtkMountState(p.FindInventory("CtkMountState"));
		if (!m) { p.GiveInventory("CtkMountState", 1); m = CtkMountState(p.FindInventory("CtkMountState")); }
		if (!m || m.gun) { return; }
		m.gun = gun; m.backpos = p.pos; m.prevweapon = p.player.ReadyWeapon; m.prevspeed = p.Speed; m.mounttime = level.maptime;
		CtkMountedMG42Pickup(gun).gunner = p;
		gun.bSolid = false;
		p.SetOrigin(gun.pos, false);
		p.Speed = 0;
		p.GiveInventory("CtkMG42Mounted", 1);
		let w = Weapon(p.FindInventory("CtkMG42Mounted"));
		if (w) { p.player.ReadyWeapon = w; p.player.PendingWeapon = WP_NOCHANGE; p.player.SetPSprite(PSP_WEAPON, w.GetReadyState()); }
		p.A_StartSound("ctk/usemg42", CHAN_ITEM);
		if (p.player == players[consoleplayer]) { Console.MidPrint(null, "You now control the MG42!"); }
	}

	void Dismount()
	{
		let p = PlayerPawn(Owner);
		if (!p || !gun) { return; }
		if (!p.CheckPosition(backpos.xy)) { return; }
		p.SetOrigin(backpos, false);
		p.Speed = prevspeed;
		CtkMountedMG42Pickup(gun).gunner = null;
		gun = null;
		p.TakeInventory("CtkMG42Mounted", 1);
		if (prevweapon && prevweapon.Owner == p) { p.player.PendingWeapon = prevweapon; }
	}

	override void DoEffect()
	{
		Super.DoEffect();
		let p = PlayerPawn(Owner);
		if (!gun || !p || !p.player) { return; }
		if (gun.bDestroyed) { gun = null; p.Speed = prevspeed; return; }
		p.SetOrigin((gun.pos.xy, p.pos.z), true);
		p.vel.xy = (0, 0);
		if (p.player.ReadyWeapon && !(p.player.ReadyWeapon is "CtkMG42Mounted")) { let w = Weapon(p.FindInventory("CtkMG42Mounted")); if (w) p.player.PendingWeapon = w; }
		if ((p.player.cmd.buttons & BT_USE) && !(p.player.oldbuttons & BT_USE) && level.maptime > mounttime + 5) { Dismount(); }
	}
}

// wp_mg42_mounted: no ammo, 12-39 per bullet (GunAttack), ATKMG42SND; attackinfo row
// {5,0,1},{5,1,2},{5,5,3},{5,1,2},{5,6,3},{6,-1,4}
class CtkMG42Mounted : CtkWeaponBase
{
	Default { Tag "Mounted MG42"; Weapon.SlotNumber 0; Weapon.SelectionOrder 9999; +WEAPON.NOAUTOFIRE; +WEAPON.CHEATNOTWEAPON; +INVENTORY.UNDROPPABLE; }
	States
	{
		Spawn: TNT1 A -1; Stop;
		Select: A061 V 1 A_Raise(64); Loop;
		Deselect: A061 V 1 A_Lower(64); Loop;
		Ready: A061 V 1 A_WeaponReady(); Loop;
		Fire:
			A061 W 3;
		Hold:
			A061 X 3 Bright A_CtkBullet(12, 28, 2.0, "ctk/atkmg42", false);
			A061 Y 3;
			A061 X 3 Bright { A_CtkBullet(12, 28, 2.0, "ctk/atkmg42", false); A_ReFire(); }
			A061 Z 3;
			Goto Ready;
	}
}

class CtkFlakJacket : Inventory
{
	Default
	{
		Radius 20; Height 64;
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Flak Jacket";
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || toucher.CountInv("CtkArmorPoints") >= 100) { return false; }
		int cur = toucher.CountInv("CtkArmorPoints");
		int add = min(50, 100 - cur);
		if (add > 0) { toucher.GiveInventory("CtkArmorPoints", add); }
		GoAwayAndDie();
		return true;
	}
	States { Spawn: A018 P -1; Stop; }
}

class CtkUberArmor : Inventory
{
	Default
	{
		Radius 20; Height 64;
		Inventory.PickupSound "ctk/getitem";
		Inventory.PickupMessage "Uber-Armor";
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || toucher.CountInv("CtkArmorPoints") >= 200) { return false; }
		toucher.GiveInventory("CtkArmorPoints", 200 - toucher.CountInv("CtkArmorPoints"));
		GoAwayAndDie();
		return true;
	}
	States { Spawn: A018 Q -1; Stop; }
}

class CtkPowerArmor : Inventory
{
	Default
	{
		Radius 20; Height 64;
		Inventory.PickupSound "ctk/bonus1up";
		Inventory.PickupMessage "Power Armor: your armor now regenerates!";
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || toucher.CountInv("CtkRegenArmorFlag") > 0) { return false; }
		toucher.GiveInventory("CtkRegenArmorFlag", 1);
		int cur = toucher.CountInv("CtkArmorPoints");
		if (cur < 100) { toucher.GiveInventory("CtkArmorPoints", 100 - cur); }
		GoAwayAndDie();
		return true;
	}
	States { Spawn: A019 E -1 Bright; Stop; }
}

class CtkHealingOrb : Inventory
{
	Default
	{
		Radius 20; Height 64;
		Inventory.PickupSound "ctk/bonus1up";
		Inventory.PickupMessage "Healing Orb: your health now regenerates!";
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || toucher.CountInv("CtkRegenHealthFlag") > 0) { return false; }
		toucher.GiveInventory("CtkRegenHealthFlag", 1);
		toucher.GiveBody(100, 100);
		GoAwayAndDie();
		return true;
	}
	States { Spawn: A019 F -1 Bright; Stop; }
}

// Flak Gun Part (tiles 360..362): collecting 3 parts assembles CtkFlakGun + 100 CtkFlakAmmo
class CtkFlakPart1 : Inventory
{
	Default
	{
		Radius 20; Height 64;
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Flakgun Component"; // GetBonus bo_flakgun_part
	}
	bool completed;
	override String PickupMessage() { return completed ? "Flakgun completed!" : "Flakgun Component"; }
	override bool TryPickup(in out Actor toucher)
	{
		if (!toucher || toucher.CountInv("CtkFlakPartCount") >= 3) { return false; }
		toucher.GiveInventory("CtkFlakPartCount", 1);
		if (toucher.CountInv("CtkFlakPartCount") >= 3)
		{
			toucher.GiveInventory("CtkFlakGun", 1);
			toucher.GiveInventory("CtkFlakAmmo", 100);
			completed = true;
		}
		GoAwayAndDie();
		return true;
	}
	States { Spawn: A019 B -1; Stop; }
}

class CtkFlakPart2 : CtkFlakPart1
{
	States { Spawn: A019 C -1; Stop; }
}

// --- Player Projectiles (wl_act2.cpp: bjfireobj speed 0x3000, bjrocketobj speed 0x5000) ---

class CtkPlayerFire : WolfFlame
{
	Default
	{
		Speed 24;
		DamageFunction (Random[CtkFlame](0, 255) >> 3);
		SeeSound "ctk/flamethrower";
	}
}

class CtkPlayerRocket : WolfRocketPlayer
{
	Default
	{
		Speed 40;
		DamageFunction (120);
		SeeSound "ctk/missilefire";
	}
	States
	{
		Death:
			ROCP A 3 Bright
			{
				A_StartSound("ctk/missilehit", CHAN_AUTO);
				A_Explode(160, 144);
			}
			ROCP BC 3 Bright;
			Stop;
	}
}

// --- Helper base for CTK firearms ---

class CtkWeaponBase : ClassicWeapon
{
	action void A_CtkBullet(int baseDmg, int randMod, double spread, Sound snd, bool useAmmo = true)
	{
		int dmg = baseDmg + (randMod > 0 ? Random[CtkGun](0, randMod - 1) : 0);
		A_StartSound(snd, CHAN_WEAPON);
		int flags = FBF_NORANDOM | (useAmmo ? FBF_USEAMMO : 0);
		A_FireBullets(spread, spread * 0.5, 1, dmg, "WolfPuff", flags);
		if (player && !(player.cheats & CF_NOTARGET)) { MapHandler.ActivateFloorCode(pos.xy, self); }
	}
}

// --- All 15 CTK Weapons (wl_agent.cpp GunAttack & attackinfo[][]) ---

class CtkKnife : WolfKnife
{
	Default
	{
		Tag "Combat Knife";
		AttackSound "ctk/atkknife";
		Weapon.SlotNumber 1;
		Weapon.SelectionOrder 99;
	}
	States
	{
		Ready:
			CKNI A 1 A_WeaponReady();
			Loop;
		Fire:
			CKNI B 3;
			CKNI C 3;
			CKNI D 3 A_WolfPunch(GameHandler.WolfRandom() >> 4, true, CPF_NOTURN, "WolfPuff", 64, meleesound:"ctk/atkknife", misssound:"ctk/atkknife");
			CKNI E 3;
			CKNI A 0 A_ReFire();
			Goto Ready;
	}
}

class CtkPistol : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Luger Pistol";
		Inventory.Icon "A018G0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Walther P38 Pistol";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 8;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 2;
		Weapon.SelectionOrder 90;
		+ClassicWeapon.NOREFIRE;
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (toucher && toucher.FindInventory("CtkPistol") && !toucher.FindInventory("CtkDualPistol"))
		{
			toucher.GiveInventory("CtkDualPistol", 1);
		}
		return Super.TryPickup(toucher);
	}
	States
	{
		Spawn: A018 G -1; Stop;
		Ready: CLUG A 1 A_WeaponReady(); Loop;
		Fire:
			CLUG B 3;
			CLUG C 3 Bright A_CtkBullet(10, 25, 2.0, "ctk/atkpistol");
			CLUG D 3;
			CLUG E 3;
			CLUG A 0 A_ReFire();
			Goto Ready;
	}
}

class CtkPistolDrop : CtkPistol { Default { Weapon.AmmoGive 4; } }

class CtkDualPistol : CtkWeaponBase
{
	Default
	{
		Tag "Dual Pistols";
		Inventory.Icon "A018G0";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 8;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 2;
		Weapon.SelectionOrder 85;
	}
	States
	{
		Ready: ADPI A 1 A_WeaponReady(); Loop;
		Fire:
			ADPI B 3;
		Hold:
			ADPI C 3 Bright A_CtkBullet(10, 25, 3.0, "ctk/atkpistol");
			ADPI D 5;
			ADPI E 3 Bright A_CtkBullet(10, 25, 3.0, "ctk/atkpistol");
			ADPI F 5 A_ReFire();
			ADPI G 3;
			Goto Ready;
	}
}

class CtkMauser : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Mauser Machine Pistol";
		Inventory.Icon "CCGUP0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "M712 Rapid-Fire Pistol";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 20;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 3;
		Weapon.SelectionOrder 80;
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (toucher && toucher.FindInventory("CtkMauser") && !toucher.FindInventory("CtkDualMauser"))
		{
			toucher.GiveInventory("CtkDualMauser", 1);
		}
		return Super.TryPickup(toucher);
	}
	States
	{
		Spawn: CCGU P -1; Stop;
		Ready: AMAU A 1 A_WeaponReady(); Loop;
		Fire:
			AMAU B 3;
		Hold:
			AMAU C 2 Bright A_CtkBullet(6, 20, 4.0, "ctk/atkmauser");
			AMAU D 2;
			AMAU C 2 Bright A_CtkBullet(6, 20, 4.0, "ctk/atkmauser");
			AMAU D 2;
			AMAU C 2 Bright A_CtkBullet(6, 20, 4.0, "ctk/atkmauser");
			AMAU D 7;
			AMAU D 2 A_ReFire();
			AMAU E 3;
			Goto Ready;
	}
}

class CtkDualMauser : CtkWeaponBase
{
	Default
	{
		Tag "Dual Mausers";
		Inventory.Icon "CCGUP0";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 20;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 3;
		Weapon.SelectionOrder 75;
	}
	States
	{
		Ready: ADMA A 1 A_WeaponReady(); Loop;
		Fire:
			ADMA B 3;
		Hold:
			ADMA C 2 Bright A_CtkBullet(6, 20, 5.0, "ctk/atkmauser");
			ADMA D 2 Bright A_CtkBullet(6, 20, 5.0, "ctk/atkmauser");
			ADMA C 2 Bright A_CtkBullet(6, 20, 5.0, "ctk/atkmauser");
			ADMA D 2 Bright A_CtkBullet(6, 20, 5.0, "ctk/atkmauser");
			ADMA E 7;
			ADMA E 2 A_ReFire();
			Goto Ready;
	}
}

class CtkKar98k : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Kar98k Rifle";
		Inventory.Icon "A018R0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Kar98k Rifle";
		Weapon.AmmoType "CtkRifleAmmo";
		Weapon.AmmoGive 5;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 4;
		Weapon.SelectionOrder 60;
		+ClassicWeapon.NOREFIRE;
	}
	States
	{
		Spawn: A018 R -1; Stop;
		Ready: AK98 A 1 A_WeaponReady(); Loop;
		Fire:
			AK98 B 3;
			AK98 C 3 Bright A_CtkBullet(50, 10, 0.0, "ctk/atkkar98");
			AK98 D 5;
			AK98 E 5 A_StartSound("ctk/kar98bolt", CHAN_WEAPON);
			AK98 F 5;
			AK98 GHI 3;
			AK98 JK 5;
			AK98 L 3;
			AK98 A 0 A_ReFire();
			Goto Ready;
	}
}

class CtkKar98kDrop : CtkKar98k { Default { Weapon.AmmoGive 3; } }

class CtkSniperRifle : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Scoped Kar98k";
		Inventory.Icon "A017Q0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Scoped Kar98k Rifle";
		Weapon.AmmoType "CtkRifleAmmo";
		Weapon.AmmoGive 5;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 4;
		Weapon.SelectionOrder 55;
		+ClassicWeapon.NOREFIRE;
	}
	States
	{
		Spawn: A017 Q -1; Stop;
		Ready: ASCP A 1 A_WeaponReady(); Loop;
		Fire:
			ASCP B 3;
			ASCP C 3 Bright A_CtkBullet(75, 10, 0.0, "ctk/atkkar98");
			ASCP D 5;
			ASCP E 5 A_StartSound("ctk/kar98bolt", CHAN_WEAPON);
			ASCP F 5;
			ASCP GHI 3;
			ASCP JK 5;
			ASCP L 3;
			ASCP A 0 A_ReFire();
			Goto Ready;
	}
}

class CtkMP40 : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "MP40";
		Inventory.Icon "CMGUP0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "MP40 Submachine Gun";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 32;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 5;
		Weapon.SelectionOrder 50;
	}
	override bool TryPickup(in out Actor toucher)
	{
		if (toucher && toucher.FindInventory("CtkMP40") && !toucher.FindInventory("CtkDualMP40"))
		{
			toucher.GiveInventory("CtkDualMP40", 1);
		}
		return Super.TryPickup(toucher);
	}
	States
	{
		Spawn: CMGU P -1; Stop;
		Ready: AMP4 A 1 A_WeaponReady(); Loop;
		Fire:
			AMP4 B 3;
		Hold:
			AMP4 C 3 Bright A_CtkBullet(8, 22, 2.0, "ctk/atkmp40");
			AMP4 D 3 A_ReFire();
			AMP4 E 3;
			Goto Ready;
	}
}

class CtkMP40Drop : CtkMP40 { Default { Weapon.AmmoGive 16; } }

class CtkDualMP40 : CtkWeaponBase
{
	Default
	{
		Tag "Dual MP40s";
		Inventory.Icon "CMGUP0";
		Weapon.AmmoType "WolfClip";
		Weapon.AmmoGive 32;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 5;
		Weapon.SelectionOrder 45;
	}
	States
	{
		Ready: ADMP A 1 A_WeaponReady(); Loop;
		Fire:
			ADMP B 3;
		Hold:
			ADMP C 3 Bright A_CtkBullet(8, 22, 4.0, "ctk/atkmp40");
			ADMP D 3 Bright { A_CtkBullet(8, 22, 4.0, "ctk/atkmp40"); A_ReFire(); }
			ADMP E 3;
			Goto Ready;
	}
}

class CtkSTG44 : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "STG44";
		Inventory.Icon "A017R0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "STG44 Assault Rifle";
		Weapon.AmmoType "CtkRifleAmmo";
		Weapon.AmmoGive 30;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 6;
		Weapon.SelectionOrder 40;
	}
	States
	{
		Spawn: A017 R -1; Stop;
		Ready: ASTG A 1 A_WeaponReady(); Loop;
		Fire:
			ASTG B 3;
		Hold:
			ASTG C 3 Bright A_CtkBullet(25, 20, 0.0, "ctk/atkstg44");
			ASTG D 3 A_ReFire();
			ASTG E 3;
			Goto Ready;
	}
}

class CtkSTG44Drop : CtkSTG44 { Default { Weapon.AmmoGive 15; } }

class CtkFlamethrower : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Flamethrower";
		Inventory.Icon "A018I0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Flamethrower";
		Weapon.AmmoType "CtkFlameAmmo";
		Weapon.AmmoGive 80;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 7;
		Weapon.SelectionOrder 35;
	}
	States
	{
		Spawn: A018 I -1; Stop;
		Ready: AFLM A 1 A_WeaponReady(); Loop;
		Fire:
			AFLM B 2;
		Hold:
			AFLM C 2 Bright { A_StartSound("ctk/flamethrower", CHAN_WEAPON); A_FireProjectile("CtkPlayerFire", 0, true, 0, -4); }
			AFLM D 2 Bright { A_FireProjectile("CtkPlayerFire", 0, true, 0, -4); A_ReFire(); }
			AFLM E 3;
			Goto Ready;
	}
}

class CtkFlamethrowerDrop : CtkFlamethrower { Default { Weapon.AmmoGive 40; } }

class CtkMG42 : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "MG42";
		Inventory.Icon "A019A0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "MG42 Portable Machine Gun";
		Weapon.AmmoType "CtkChaingunAmmo";
		Weapon.AmmoGive 80;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 8;
		Weapon.SelectionOrder 30;
	}
	States
	{
		Spawn: A019 A -1; Stop;
		Ready: AM42 A 1 A_WeaponReady(); Loop;
		Fire:
			AM42 B 3;
		Hold:
			AM42 C 2 Bright A_CtkBullet(8, 28, 2.0, "ctk/atkmg42");
			AM42 D 2 Bright { A_CtkBullet(8, 28, 2.0, "ctk/atkmg42"); A_ReFire(); }
			AM42 E 3;
			Goto Ready;
	}
}

class CtkMG42Drop : CtkMG42 { Default { Weapon.AmmoGive 40; } }

class CtkChaingun : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Chaingun";
		Inventory.Icon "A018K0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Chaingun";
		Weapon.AmmoType "CtkChaingunAmmo";
		Weapon.AmmoGive 80;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 8;
		Weapon.SelectionOrder 25;
	}
	States
	{
		Spawn: A018 K -1; Stop;
		Ready: ACHG A 1 A_WeaponReady(); Loop;
		Fire:
			ACHG B 2;
		Hold:
			ACHG C 2 Bright A_CtkBullet(10, 30, 3.0, "ctk/atkchaingun");
			ACHG D 2 Bright { A_CtkBullet(10, 30, 3.0, "ctk/atkchaingun"); A_ReFire(); }
			ACHG E 3;
			Goto Ready;
	}
}

class CtkChaingunDrop : CtkChaingun { Default { Weapon.AmmoGive 40; } }

class CtkPanzerschreck : CtkWeaponBase
{
	Default
	{
		Radius 20; Height 64;
		Tag "Panzerschreck";
		Inventory.Icon "A018M0";
		Inventory.PickupSound "ctk/getweapon";
		Inventory.PickupMessage "Panzerschreck";
		Weapon.AmmoType "CtkRocketAmmo";
		Weapon.AmmoGive 2;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 9;
		Weapon.SelectionOrder 20;
		+Weapon.EXPLOSIVE;
		+ClassicWeapon.NOREFIRE;
	}
	States
	{
		Spawn: A018 M -1; Stop;
		Ready: APZS A 1 A_WeaponReady(); Loop;
		Fire:
			APZS B 3;
			APZS C 3 Bright
			{
				A_StartSound("ctk/missilefire", CHAN_WEAPON);
				A_FireProjectile("CtkPlayerRocket", 0, true, 0, -4);
				if (player && !(player.cheats & CF_NOTARGET)) { MapHandler.ActivateFloorCode(pos.xy, self); }
			}
			APZS D 3;
			APZS E 32;
			APZS F 3;
			APZS G 3;
			APZS A 0 A_ReFire();
			Goto Ready;
	}
}

class CtkPanzerschreckDrop : CtkPanzerschreck { Default { Weapon.AmmoGive 1; } }

class CtkFlakGun : CtkWeaponBase
{
	Default
	{
		Tag "Flak Gun";
		Inventory.Icon "A019B0";
		Weapon.AmmoType "CtkFlakAmmo";
		Weapon.AmmoGive 100;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 0;
		Weapon.SelectionOrder 10;
	}
	States
	{
		Ready: AFLK A 1 A_WeaponReady(); Loop;
		Fire:
			AFLK B 4;
		Hold:
			AFLK C 4 Bright A_CtkBullet(100, 0, 3.0, "ctk/atkflakgun");
			AFLK D 4 Bright { A_CtkBullet(100, 0, 3.0, "ctk/atkflakgun"); A_ReFire(); }
			AFLK E 4;
			Goto Ready;
	}
}
