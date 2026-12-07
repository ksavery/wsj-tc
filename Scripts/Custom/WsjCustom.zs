// WSJ TC custom rules:
// - Coming of the Storm (COT): 150 clip cap + CotKnife / CotPistol start items
// - Castle Totenkopf SDL (CTK): 200 clip cap, CtkKnife/CtkPistol starter swap,
//   CtkArmorHandler, Power Armor & Healing Orb 10-tic regeneration (wl_play.cpp),
//   (CTK shows flak parts only as pickup messages, its armor in its own bar).
// - Operation: Heimzahlung (HZL): HUD armor readout matching HZAHLUNG.EXE DrawArmor().
class WsjCustomRules : EventHandler
{
	override void PlayerEntered(PlayerEvent e)
	{
		if (!WsjTcGame.Playing()) { return; }
		String fam = WsjTcGame.CurrentFamily();
		let p = players[e.PlayerNumber].mo;
		if (!p) { return; }

		if (fam == "COT")
		{
			let ammo = p.FindInventory("WolfClip");
			if (ammo && ammo.MaxAmount < 150) { ammo.MaxAmount = 150; }
			if (ammo && ammo.Amount < 16) { p.GiveInventory("WolfClip", 16 - ammo.Amount); }
			// its own knife and pistol in place of the stock ones (both were carried)
			SwapWeapon(p, "WolfKnife", "CotKnife");
			SwapWeapon(p, "WolfPistol", "CotPistol");
			if (!p.FindInventory("CotKnife")) { p.GiveInventory("CotKnife", 1); }
			if (!p.FindInventory("CotPistol")) { p.GiveInventory("CotPistol", 1); }
		}
		else if (fam == "CTK")
		{
			// maxammo[ammo_bullet] = 200 (wl_agent.cpp)
			let ammo = p.FindInventory("WolfClip");
			if (ammo && ammo.MaxAmount < 200) { ammo.MaxAmount = 200; }
			if (!p.FindInventory("CtkArmorHandler")) { p.GiveInventory("CtkArmorHandler", 1); }
			SwapWeapon(p, "WolfKnife", "CtkKnife");
			int before = ammo ? ammo.Amount : 0;
			bool fresh = p.FindInventory("WolfPistol") != null;
			SwapWeapon(p, "WolfPistol", "CtkPistol");
			if (fresh && ammo) { ammo.Amount = before; } // NewGame / Died: STARTAMMO 8, the swap adds none
		}
	}

	private void SwapWeapon(Actor p, Class<Weapon> oldCls, Class<Weapon> newCls)
	{
		let oldW = p.FindInventory(oldCls);
		if (!oldW || p.FindInventory(newCls)) { return; }
		bool wasReady = p.player && p.player.ReadyWeapon == oldW;
		p.GiveInventory(newCls, 1);
		p.RemoveInventory(oldW);
		oldW.Destroy();
		if (wasReady && p.player)
		{
			let nw = Weapon(p.FindInventory(newCls));
			if (nw) { p.player.ReadyWeapon = nw; p.player.PendingWeapon = WP_NOCHANGE; }
		}
	}

	override void WorldTick()
	{
		if (!WsjTcGame.Playing() || WsjTcGame.CurrentFamily() != "CTK") { return; }
		// Power Armor & Healing Orb regeneration: +1 every 20 Wolf tics = 10 Doom tics up to 100 (wl_play.cpp)
		if ((level.maptime % 10) != 0) { return; }
		for (int i = 0; i < MAXPLAYERS; i++)
		{
			if (!playeringame[i] || !players[i].mo) { continue; }
			let p = players[i].mo;
			if (p.Health <= 0) { continue; }
			if (p.CountInv("CtkRegenHealthFlag") > 0 && p.Health < 100)
			{
				p.GiveBody(1, 100);
			}
			if (p.CountInv("CtkRegenArmorFlag") > 0 && p.CountInv("CtkArmorPoints") < 100)
			{
				p.GiveInventory("CtkArmorPoints", 1);
			}
		}
	}

}
