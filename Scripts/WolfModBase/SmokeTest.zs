// Headless smoke-test handler for automated verification via tools/headless.sh.
//   +wolfmod_test smoke   map loaded + a census; FAILs when nothing spawned or
//                         a pickup/solid static has no sprite (a bad frame reference)
//   +wolfmod_test census  the same, plus a count of every spawned class
class WolfModSmokeTest : EventHandler
{
	bool reported;

	override void WorldLoaded(WorldEvent e)
	{
		reported = false;
	}

	override void WorldTick()
	{
		CVar cv = CVar.FindCVar("wolfmod_test");
		if (!cv || !cv.GetString().Length() || reported || level.maptime < 15) { return; }

		reported = true;
		String mode = cv.GetString();
		if (mode != "smoke" && mode != "census") { return; }

		MapHandler h = MapHandler.Get();
		String name = h && h.curmap ? h.curmap.mapname : level.MapName;
		int light = level.sectors.Size() > 0 ? level.sectors[0].lightlevel : -1;

		Array<String> classes;
		Array<int> counts;
		int total, enemies, items, broken;
		String brokenlist;
		ThinkerIterator it = ThinkerIterator.Create("Actor");
		Actor mo;
		while (mo = Actor(it.Next()))
		{
			if (mo.player || mo.bNOSECTOR) { continue; }
			total++;
			if (mo.bISMONSTER) { enemies++; }
			if (mo is "Inventory") { items++; }
			// sprite 0 is TNT1 (invisible): fine for markers, wrong for pickups and statics
			if (mo.sprite == 0 && (mo is "Inventory" || mo.bSOLID))
			{
				broken++;
				if (broken <= 8) { brokenlist.AppendFormat(" %s", mo.GetClassName()); }
			}
			String cn = mo.GetClassName();
			int k = classes.Find(cn);
			if (k == classes.Size()) { classes.Push(cn); counts.Push(1); }
			else { counts[k]++; }
		}

		bool ok = total > 0 && broken == 0;
		console.printf("WOLFMODTEST %s %s map=%s sectors=%d light=%d actors=%d enemies=%d items=%d broken=%d%s",
			mode, ok ? "PASS" : "FAIL", name, level.sectors.Size(), light, total, enemies, items, broken, brokenlist);

		if (mode == "census")
		{
			for (int i = 0; i < classes.Size(); i++) { console.printf("WOLFMODCENSUS %s %d", classes[i], counts[i]); }
		}
	}
}
