"""The games this repo stages (tools/stage.py). Extras: (glob inside the source, pk3 folder, exclude glob)."""
DATA_PK3 = "WsjTc-data.pk3"
GAMES = [
    dict(title="Coming of the Storm", ext="COT", source_ext="WSJ", gamemaps_md5="e0410d6b", palette="Spear.pal",
         download="cstorm.zip (Wolf3D.net)", digisounds=True, adlibsfx=True, starsky="CSTORM.EXE",
         extras=[("*HELPART.WSJ", "Data/COT", "")]),
    dict(title="Project: Eisenritter", ext="EIS", source_ext="WSJ", gamemaps_md5="8fc69313", palette="Wolf3D.pal",
         download="prjeisen.zip (Wolf3D.net)", digisounds=True, adlibsfx=True,
         extras=[("*HELPART.WSJ", "Data/EIS", "")]),
    dict(title="Castle Totenkopf SDL", ext="CTK", source_ext="WL6", gamemaps_md5="d46314a9", palette="CTK.pal", skies=(36, 51),
         download="totenkopf-sdl.zip (Wolf3D.net)",
         extras=[("*TRACK*.ogg", "Music/CTK", ""), ("*.ogg", "Sounds/CTK", "*TRACK*.ogg"), ("*HELPART.WL6", "Data/CTK", "")]),
    dict(title="Castle Totenkopf v1.2", ext="CTO", source_ext="WL6", gamemaps_md5="371a292f", palette="Wolf3D.pal",
         download="totenkopfv12.zip (Wolf3D.net)", digisounds=True, adlibsfx=True,
         extras=[("*HELPART.WL6", "Data/CTO", "")]),
    dict(title="Operation: Heimzahlung", ext="HZL", source_ext="WSJ", gamemaps_md5="8c3cd2d4", palette="HZL.pal",
         download="hzahlung.zip (Wolf3D.net)", digisounds=True, adlibsfx=True,
         extras=[("*HELPART.WSJ", "Data/HZL", "")]),
]
