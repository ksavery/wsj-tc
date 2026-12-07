// Read This! (main menu and F1) for each WSJ game's own help text, staged by tools/games.py
// from the game's download: Coming of the Storm, Project: Eisenritter and Operation:
// Heimzahlung ship HELPART.WSJ, Castle Totenkopf v1.2 and SDL HELPART.WL6. Drawn by
// WolfModReadThis (WL_TEXT.C layout); page edges are VGAGRAPH 6-9 (CTK SDL: 3-6), the page
// counter white on Eisenritter's dark box, black on the others' yellow plaques.
class CotReadThis : WolfModReadThis
{
	override void Configure() { Super.Configure(); helpfile = "Data/COT/HELPART.WSJ"; prefix = "COTV"; }
}

class EisReadThis : WolfModReadThis
{
	override void Configure() { Super.Configure(); helpfile = "Data/EIS/HELPART.WSJ"; prefix = "EISV"; countercolor = 0xFFFFFFFF; }
}

class CtkReadThis : WolfModReadThis
{
	override void Configure() { Super.Configure(); helpfile = "Data/CTK/HELPART.WL6"; prefix = "CTKV"; edgepic = 3; }
}

class CtoReadThis : WolfModReadThis
{
	override void Configure() { Super.Configure(); helpfile = "Data/CTO/HELPART.WL6"; prefix = "CTOV"; }
}

class HzlReadThis : WolfModReadThis
{
	override void Configure() { Super.Configure(); helpfile = "Data/HZL/HELPART.WSJ"; prefix = "HZLV"; }
}

class WsjHelpMenu : WolfModHelpMenu
{
	override Name ReaderFor()
	{
		String ext = WsjTcExtension.ActiveExt("");
		if (ext == "COT") { return 'CotReadThis'; }
		if (ext == "EIS") { return 'EisReadThis'; }
		if (ext == "CTK") { return 'CtkReadThis'; }
		if (ext == "CTO") { return 'CtoReadThis'; }
		if (ext == "HZL") { return 'HzlReadThis'; }
		return 'None';
	}
}
