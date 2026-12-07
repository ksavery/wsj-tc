// Games: the games in this pack: extension, title, map numbers
class WsjTcGame
{
	static clearscope bool, String, String, int, int Info(String ext)
	{
		ext = ext.MakeUpper();
		if (ext == "COT") { return true, "COT", "Coming of the Storm", 9000, 0; }
		if (ext == "EIS") { return true, "EIS", "Project: Eisenritter", 2000, 0; }
		if (ext == "CTK") { return true, "CTK", "Castle Totenkopf SDL", 3000, 0; }
		if (ext == "CTO") { return true, "CTO", "Castle Totenkopf v1.2", 4000, 0; }
		if (ext == "HZL") { return true, "HZL", "Operation: Heimzahlung", 5000, 0; }
		return false, "", "", -1, 0;
	}

	static clearscope bool IsGame(String ext) { return MapBase(ext) > -1; }

	static clearscope String Family(String ext)
	{
		bool found; String family;
		[found, family] = Info(ext);
		return family;
	}

	static clearscope String Title(String ext)
	{
		bool found; String family, title;
		[found, family, title] = Info(ext);
		return title;
	}

	static clearscope int MapBase(String ext)
	{
		bool found; String family, title; int base;
		[found, family, title, base] = Info(ext);
		return base;
	}

	static clearscope int GameType(String ext)
	{
		bool found; String family, title; int base, gtype;
		[found, family, title, base, gtype] = Info(ext);
		return gtype;
	}

	static clearscope int MapNumber(String ext, int slot)
	{
		int base = MapBase(ext);
		return base > -1 ? base + slot + 1 : -1;
	}

	static clearscope ParsedMap CurrentMap()
	{
		MapHandler h = MapHandler.Get();
		if (!h) { return null; }
		return h.curmap ? h.curmap : h.queuedmap;
	}

	static clearscope bool Playing()
	{
		ParsedMap pm = CurrentMap();
		return pm && IsGame(pm.extension);
	}

	static clearscope String CurrentFamily()
	{
		ParsedMap pm = CurrentMap();
		return pm ? Family(pm.extension) : "";
	}
}
