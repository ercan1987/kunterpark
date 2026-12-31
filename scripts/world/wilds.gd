class_name Wilds
extends Node3D
## Wildnis der Länder. Drei Schichten, alle nur in den fernen Ländern:
## innen  – Bewuchs und Verwehungen auf allen freien Feldern. Wo gebaut wird, verschwinden sie von selbst.
## außen  – dichte Landschaft zwischen Zaun und Ufer, mit großen Schaustücken an festen Plätzen.
## Ferne  – riesige Kulissen rund um die Insel, dazu Tiere, Nebel und Lichtstrahlen in der Luft.

const FIELD := 12

## innen: [Modell, Versuche je Feld, freier Platz ringsum in Feldern, kleinste und größte Größe, so viele im Tief (Fleckenmuster 0..1), hoch?]
const INNER := {
	"jungle": [["mid", 2, 3, 0.62, 0.95, 0.35, true], ["palmlow", 5, 2, 0.8, 1.25, 0.3, true], ["treefern", 7, 2, 0.75, 1.2, 0.3, true], ["banana", 9, 1, 0.7, 1.15, 0.3, true], ["log", 1, 2, 0.7, 0.9, 0.0, false], ["rafflesia", 2, 1, 0.7, 1.1, 0.0, false],
		["bush", 34, 1, 0.65, 1.25, 0.2, false], ["monstera", 54, 0, 0.6, 1.25, 0.2, false], ["bloom0", 12, 0, 0.6, 1.0, 0.4, false], ["bloom1", 11, 0, 0.6, 1.0, 0.4, false], ["fern", 78, 0, 0.55, 1.25, 0.0, false]],
	"desert": [["saguaro", 5, 2, 0.45, 0.85, 0.3, true], ["palm", 2, 2, 0.6, 0.85, 0.4, true], ["hoodoo", 1, 3, 0.45, 0.65, 0.2, true], ["ripple0", 11, 2, 1.0, 2.1, 0.0, false], ["ripple1", 10, 2, 1.0, 2.0, 0.0, false], ["stone", 5, 1, 0.5, 1.1, 0.0, false], ["skull", 1, 1, 0.8, 1.2, 0.0, false], ["jar", 1, 1, 0.7, 1.0, 0.0, false],
		["pear", 6, 1, 0.6, 1.1, 0.35, false], ["aloe", 9, 0, 0.6, 1.1, 0.35, false], ["barrel", 10, 1, 0.6, 1.15, 0.2, false], ["grass", 44, 0, 0.7, 1.3, 0.25, false]],
	"cloud": [["bow", 1, 3, 0.35, 0.5, 0.35, true], ["floss0", 2, 3, 0.45, 0.65, 0.3, true], ["lolly", 3, 2, 0.5, 0.75, 0.2, true], ["moonlamp", 2, 2, 0.75, 1.0, 0.0, true], ["cane", 5, 1, 0.55, 0.9, 0.2, true], ["heap0", 4, 2, 0.40, 0.62, 0.0, false],
		["crystal", 7, 1, 0.7, 1.2, 0.2, false], ["shroom", 9, 1, 0.55, 1.0, 0.25, false], ["flosslow", 16, 1, 0.6, 1.2, 0.2, false], ["bell", 14, 0, 0.6, 1.0, 0.3, false], ["starbloom", 26, 0, 0.6, 1.1, 0.0, false]],
	"deep": [["vent", 1, 3, 0.45, 0.65, 0.3, true], ["clam", 1, 2, 0.6, 0.9, 0.0, false], ["kelplow", 44, 1, 0.7, 1.7, 0.6, false], ["table", 5, 1, 0.7, 1.2, 0.3, false], ["garden0", 7, 1, 0.7, 1.3, 0.2, false], ["garden1", 7, 1, 0.7, 1.3, 0.2, false], ["garden2", 7, 1, 0.7, 1.3, 0.2, false],
		["fan", 6, 1, 0.7, 1.2, 0.3, false], ["tubes", 7, 1, 0.7, 1.2, 0.2, false], ["brain", 8, 1, 0.6, 1.2, 0.2, false], ["anemone", 7, 1, 0.6, 1.05, 0.2, false]],
	"dino": [["basalt", 2, 2, 0.8, 1.2, 0.0, true], ["horsetail", 5, 2, 0.6, 0.95, 0.3, true], ["treefern", 5, 2, 0.75, 1.1, 0.3, true], ["cycad", 11, 1, 0.65, 1.1, 0.3, true], ["spring", 2, 2, 0.75, 1.3, 0.0, false], ["nest", 1, 2, 0.8, 1.05, 0.0, false], ["skull", 1, 1, 0.7, 1.0, 0.0, false], ["bones", 2, 1, 0.7, 1.1, 0.0, false],
		["track", 3, 2, 0.8, 1.2, 0.0, false], ["crack", 2, 1, 0.8, 1.3, 0.0, false], ["rock", 7, 1, 0.5, 1.0, 0.0, false], ["bloom", 16, 0, 0.6, 1.05, 0.35, false], ["fern", 120, 0, 0.6, 1.35, 0.25, false]],
	"snow": [["icebig", 1, 3, 0.45, 0.7, 0.0, true], ["pond", 2, 2, 0.8, 1.15, 0.0, false], ["fir1", 2, 3, 0.45, 0.62, 0.3, true], ["man", 1, 2, 0.6, 0.75, 0.0, true], ["rock", 3, 1, 0.6, 1.0, 0.0, false], ["ice", 7, 1, 0.7, 1.3, 0.2, false],
		["firlow", 14, 1, 0.7, 1.35, 0.3, false], ["drift0", 40, 1, 0.8, 1.7, 0.0, false], ["drift1", 34, 1, 0.8, 1.6, 0.0, false], ["bump", 60, 0, 0.6, 1.2, 0.0, false]],
	"spuk": [["crook1", 2, 3, 0.7, 1.0, 0.2, true], ["crook", 4, 3, 0.6, 0.9, 0.3, true], ["scare", 1, 2, 0.8, 1.05, 0.0, true], ["corn", 9, 1, 0.65, 1.0, 0.45, true], ["lantern", 2, 2, 0.75, 1.0, 0.0, true], ["web", 1, 2, 0.7, 0.95, 0.0, true],
		["patch", 6, 2, 0.6, 1.0, 0.15, false], ["heap", 2, 2, 0.6, 0.95, 0.0, false], ["stump", 3, 1, 0.6, 0.95, 0.0, false], ["pumpkin", 14, 1, 0.5, 1.0, 0.2, false], ["shroom", 9, 1, 0.6, 1.15, 0.25, false], ["leaves", 20, 1, 0.7, 1.3, 0.2, false], ["bloom", 16, 0, 0.7, 1.1, 0.35, false], ["tuft", 70, 0, 0.6, 1.2, 0.25, false]],
	"xmas": [["fir", 3, 2, 0.45, 0.72, 0.3, true], ["fir1", 4, 2, 0.5, 0.8, 0.3, true], ["cane", 3, 2, 0.6, 0.9, 0.15, true], ["lamp", 2, 3, 0.75, 0.95, 0.0, true], ["man", 1, 2, 0.75, 1.05, 0.0, true], ["lolly", 3, 2, 0.55, 0.8, 0.2, true],
		["gifts", 3, 2, 0.6, 0.95, 0.0, false], ["blocks", 2, 1, 0.6, 0.95, 0.0, false], ["pepper", 4, 1, 0.6, 1.0, 0.15, false], ["gum", 9, 1, 0.55, 1.05, 0.2, false], ["drop", 22, 1, 0.6, 1.3, 0.1, false], ["holly", 10, 1, 0.65, 1.1, 0.3, false], ["bloom", 16, 0, 0.7, 1.1, 0.35, false], ["tuft", 60, 0, 0.6, 1.2, 0.3, false]],
}
## Saum: [am Weg, am Haus], je Feldkante ein Stück
const HEM := {"jungle": ["edge", "edge"], "snow": ["berm", "berm"], "desert": ["berm", "berm"], "cloud": ["edge", "edge"], "deep": ["edge", "edge"], "dino": ["edge", "edge"], "spuk": ["edge", "edge"], "xmas": ["edge", "edge"]}
## außen: [Modell, Anzahl auf der kleinsten Insel, kleinste und größte Größe, Abstand zum Zaun ab, bis, Abstand zueinander, tief im Boden]
const OUTER := {
	"jungle": [["giant0", 30, 0.75, 1.15, 7.0, 40.0, 6.0, 0.2], ["giant1", 26, 0.75, 1.1, 9.0, 40.0, 6.0, 0.2], ["mid", 90, 0.8, 1.4, 3.5, 40.0, 3.0, 0.1], ["palm", 60, 0.7, 1.15, 2.5, 40.0, 2.6, 0.1], ["bamboo", 26, 0.8, 1.3, 2.5, 30.0, 2.4, 0.0],
		["treefern", 70, 0.8, 1.6, 1.6, 34.0, 1.8, 0.0], ["banana", 90, 0.8, 1.5, 1.5, 34.0, 1.6, 0.0], ["bush", 170, 0.9, 2.0, 1.2, 36.0, 1.2, 0.0], ["monstera", 170, 0.9, 1.8, 1.0, 30.0, 0.9, 0.0], ["fern", 190, 0.9, 1.8, 1.0, 34.0, 0.8, 0.0], ["bloom0", 40, 0.8, 1.4, 1.2, 14.0, 1.0, 0.0], ["bloom1", 40, 0.8, 1.4, 1.2, 14.0, 1.0, 0.0]],
	"desert": [["saguaro", 60, 0.7, 1.35, 2.5, 38.0, 3.2, 0.1], ["palm", 16, 0.8, 1.2, 2.5, 30.0, 3.0, 0.1], ["hoodoo", 14, 0.8, 1.6, 5.0, 38.0, 5.0, 0.2], ["ripple0", 90, 1.6, 3.8, 1.5, 42.0, 2.0, 0.1], ["ripple1", 70, 1.6, 3.6, 1.5, 42.0, 2.0, 0.1], ["stone", 40, 0.8, 2.4, 1.4, 42.0, 2.0, 0.1], ["pear", 34, 0.8, 1.6, 1.3, 34.0, 1.6, 0.0],
		["barrel", 44, 0.8, 1.7, 1.2, 34.0, 1.5, 0.0], ["aloe", 46, 0.8, 1.5, 1.2, 30.0, 1.2, 0.0], ["skull", 5, 1.0, 1.5, 2.0, 20.0, 2.0, 0.0], ["grass", 140, 0.8, 1.6, 1.0, 34.0, 0.9, 0.0]],
	"cloud": [["floss0", 44, 0.8, 1.35, 3.5, 36.0, 3.6, 0.1], ["floss1", 34, 0.8, 1.3, 5.0, 38.0, 3.8, 0.1], ["heap1", 60, 0.8, 1.7, 3.0, 44.0, 4.4, 0.5], ["heap0", 70, 0.6, 1.4, 1.8, 44.0, 3.0, 0.4], ["lolly", 24, 0.8, 1.5, 2.0, 26.0, 2.6, 0.1], ["cane", 34, 0.9, 1.7, 1.4, 26.0, 1.8, 0.1], ["moonlamp", 14, 1.0, 1.5, 2.0, 20.0, 2.4, 0.1],
		["crystal", 34, 0.9, 2.4, 1.4, 34.0, 1.4, 0.0], ["shroom", 40, 0.9, 1.9, 1.3, 30.0, 1.4, 0.0], ["flosslow", 70, 0.9, 1.8, 1.1, 34.0, 1.2, 0.0], ["bell", 50, 0.8, 1.4, 1.0, 26.0, 0.9, 0.0], ["starbloom", 80, 0.8, 1.5, 1.0, 30.0, 0.8, 0.0]],
	"deep": [["kelp0", 80, 0.7, 1.2, 4.0, 40.0, 2.4, 0.2], ["kelp1", 80, 0.7, 1.25, 3.0, 40.0, 2.2, 0.2], ["vent", 10, 1.0, 1.8, 6.0, 34.0, 5.0, 0.2], ["table", 34, 1.2, 2.6, 1.8, 34.0, 2.4, 0.1], ["garden0", 30, 1.0, 2.2, 1.4, 36.0, 2.0, 0.1], ["garden1", 30, 1.0, 2.2, 1.4, 36.0, 2.0, 0.1], ["garden2", 30, 1.0, 2.2, 1.4, 36.0, 2.0, 0.1],
		["fan", 30, 1.0, 2.4, 1.4, 34.0, 1.6, 0.0], ["tubes", 34, 1.0, 2.2, 1.4, 34.0, 1.5, 0.0], ["brain", 34, 1.0, 2.4, 1.4, 34.0, 1.8, 0.0], ["anemone", 24, 0.9, 1.7, 1.4, 26.0, 1.4, 0.0], ["kelplow", 260, 0.9, 2.2, 1.0, 40.0, 0.8, 0.0]],
	"dino": [["arau0", 30, 0.75, 1.2, 6.0, 40.0, 6.0, 0.2], ["arau1", 22, 0.7, 1.1, 9.0, 40.0, 6.5, 0.2], ["tailbig", 46, 0.6, 1.15, 3.0, 38.0, 3.4, 0.1], ["treefern", 90, 0.8, 1.6, 2.0, 38.0, 2.4, 0.1], ["cycad", 110, 0.8, 1.7, 1.4, 38.0, 1.8, 0.1], ["basaltbig", 12, 0.6, 1.2, 5.0, 36.0, 6.0, 0.3], ["basalt", 24, 1.0, 2.0, 2.0, 36.0, 3.0, 0.1],
		["spring", 16, 1.0, 2.4, 2.5, 26.0, 4.0, 0.0], ["nest", 7, 1.1, 1.7, 2.0, 14.0, 4.0, 0.0], ["crack", 16, 1.0, 2.0, 1.5, 30.0, 2.0, 0.0], ["rock", 60, 0.8, 2.2, 1.2, 38.0, 1.8, 0.1], ["bloom", 60, 0.9, 1.6, 1.0, 20.0, 0.9, 0.0], ["fern", 330, 0.9, 2.0, 0.9, 38.0, 0.8, 0.0]],
	"snow": [["fir0", 95, 0.75, 1.3, 4.0, 40.0, 3.8, 0.1], ["fir1", 85, 0.7, 1.25, 2.8, 40.0, 3.2, 0.1], ["icebig", 16, 0.7, 1.5, 4.0, 38.0, 4.0, 0.2], ["rock", 26, 0.9, 2.2, 1.8, 40.0, 2.4, 0.1], ["ice", 40, 0.9, 2.2, 1.4, 40.0, 1.5, 0.0], ["firlow", 90, 0.8, 1.7, 1.4, 38.0, 1.4, 0.0],
		["drift0", 190, 1.2, 3.2, 1.2, 42.0, 2.0, 0.1], ["drift1", 150, 1.2, 3.0, 1.2, 42.0, 2.0, 0.1], ["bump", 120, 0.9, 2.0, 0.8, 30.0, 1.2, 0.0]],
	"spuk": [["big0", 34, 0.75, 1.2, 6.0, 40.0, 6.0, 0.2], ["big1", 26, 0.7, 1.1, 7.0, 40.0, 6.0, 0.2], ["crook", 60, 0.9, 1.7, 2.5, 38.0, 3.2, 0.1], ["crook1", 26, 0.9, 1.6, 2.5, 34.0, 3.6, 0.1], ["corn", 90, 0.9, 1.4, 1.6, 34.0, 1.3, 0.0], ["lantern", 18, 1.0, 1.4, 1.6, 24.0, 4.0, 0.0], ["scare", 8, 1.1, 1.5, 2.0, 20.0, 5.0, 0.0],
		["patch", 50, 0.9, 2.2, 1.6, 34.0, 2.4, 0.0], ["heap", 14, 1.0, 2.0, 1.6, 24.0, 3.4, 0.0], ["stump", 20, 1.0, 1.7, 1.4, 26.0, 2.2, 0.0], ["pumpkin", 80, 0.8, 1.9, 1.0, 34.0, 1.3, 0.0], ["shroom", 60, 0.9, 2.2, 1.2, 34.0, 1.5, 0.0], ["web", 8, 1.0, 1.4, 2.0, 18.0, 4.0, 0.0], ["leaves", 110, 0.9, 2.0, 1.0, 36.0, 1.4, 0.0], ["bloom", 50, 0.9, 1.5, 1.0, 20.0, 0.9, 0.0], ["tuft", 240, 0.9, 1.8, 0.9, 38.0, 0.8, 0.0]],
	"xmas": [["big0", 44, 0.7, 1.15, 5.0, 40.0, 5.0, 0.2], ["big1", 18, 0.7, 1.05, 7.0, 34.0, 7.0, 0.2], ["fir", 70, 0.9, 1.7, 2.4, 38.0, 2.8, 0.1], ["fir1", 90, 0.9, 1.8, 2.0, 40.0, 2.6, 0.1], ["cane", 40, 0.9, 2.0, 1.6, 30.0, 2.6, 0.1], ["lamp", 18, 1.0, 1.4, 1.6, 24.0, 4.0, 0.0], ["man", 9, 1.1, 1.7, 2.0, 18.0, 4.5, 0.0],
		["lolly", 34, 0.9, 1.9, 1.6, 30.0, 2.4, 0.0], ["gifts", 26, 0.9, 2.0, 1.6, 28.0, 3.0, 0.0], ["blocks", 14, 1.0, 2.0, 1.6, 22.0, 3.0, 0.0], ["pepper", 30, 0.9, 2.2, 1.2, 30.0, 1.8, 0.0], ["gum", 70, 0.8, 2.2, 1.0, 34.0, 1.4, 0.0], ["drop", 120, 0.9, 2.4, 1.0, 38.0, 1.5, 0.0], ["holly", 90, 0.9, 1.8, 1.2, 36.0, 1.3, 0.0], ["bloom", 60, 0.9, 1.6, 1.0, 20.0, 0.9, 0.0], ["tuft", 200, 0.9, 1.9, 0.9, 38.0, 0.8, 0.0]],
}
## Schaustücke: [Modell, x-Seite (-1 links, 0 hinten, 1 rechts), Lage entlang der Seite 0..1, Abstand zum Zaun, Drehung in Grad, Größe]
const SHOW := {
	"jungle": [["cliff", 0, 0.5, 25.0, 0.0, 1.0], ["head", -1, 0.30, 5.5, 90.0, 1.35], ["ruin", 1, 0.42, 5.0, -90.0, 1.25], ["head", 1, 0.86, 6.5, -70.0, 1.0], ["ruin", -1, 0.78, 6.0, 80.0, 1.1], ["ruin", 0, 0.13, 6.0, 10.0, 1.2]],
	"desert": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["oasis", -1, 0.34, 9.5, 90.0, 1.15], ["sphinx", 1, 0.40, 9.0, -90.0, 0.95], ["ribs", 1, 0.78, 7.0, 20.0, 0.95], ["obelisk", -1, 0.62, 3.6, 0.0, 1.0], ["obelisk", -1, 0.70, 3.6, 0.0, 1.0], ["arch", -1, 0.90, 9.0, 70.0, 1.0], ["camels", -1, 0.48, 4.0, 100.0, 1.0], ["arch", 0, 0.12, 8.0, 15.0, 0.95], ["camels", 1, 0.58, 4.0, -80.0, 0.95]],
	"cloud": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["moon", 1, 0.40, 9.0, -60.0, 1.15], ["arch", -1, 0.40, 8.0, 80.0, 1.0], ["arch", 1, 0.80, 8.0, 95.0, 0.8], ["moon", -1, 0.82, 9.0, 40.0, 0.7]],
	"deep": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["ship", -1, 0.36, 8.0, 15.0, 1.25], ["arch", 1, 0.42, 8.0, -85.0, 1.25], ["statue", 1, 0.76, 7.0, 0.0, 1.0], ["statue", -1, 0.76, 7.0, 30.0, 0.9], ["clam", -1, 0.60, 3.6, 90.0, 1.4], ["arch", 0, 0.12, 8.0, 20.0, 1.0], ["clam", 1, 0.60, 3.6, -90.0, 1.2]],
	"dino": [["cliff", 0, 0.5, 27.0, 0.0, 1.0], ["bronto", -1, 0.34, 9.0, 100.0, 1.0], ["rex", 1, 0.40, 6.0, -90.0, 1.0], ["family", 1, 0.60, 4.5, -80.0, 1.1], ["ribs", -1, 0.72, 8.5, 12.0, 0.9], ["terrace", 1, 0.80, 8.0, -90.0, 0.95], ["terrace", 0, 0.13, 8.0, 10.0, 1.0], ["bronto", 0, 0.86, 11.0, -30.0, 0.85], ["family", -1, 0.54, 4.5, 90.0, 0.9]],
	"snow": [["cliff", 0, 0.5, 27.0, 0.0, 1.0], ["arch", -1, 0.36, 7.0, 80.0, 1.25], ["igloo", 1, 0.44, 6.5, -80.0, 1.05], ["igloo", 1, 0.58, 8.0, -110.0, 0.8], ["penguins", 1, 0.50, 3.0, -90.0, 0.9], ["bear", -1, 0.62, 4.0, 100.0, 1.0], ["man", -1, 0.80, 3.6, 80.0, 1.3], ["man", 1, 0.88, 4.0, -70.0, 1.1], ["penguins", 0, 0.28, 4.5, 10.0, 0.95], ["bear", 0, 0.74, 5.0, -20.0, 1.1]],
	"spuk": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["house", -1, 0.36, 8.0, 85.0, 1.0], ["cat", 1, 0.40, 8.0, -80.0, 0.95], ["jack", 1, 0.70, 8.5, -85.0, 0.95], ["kettle", -1, 0.66, 7.0, 90.0, 0.95], ["ghosts", -1, 0.52, 4.0, 90.0, 1.0], ["ghosts", 1, 0.55, 4.5, -90.0, 1.1], ["house", 0, 0.12, 9.0, 15.0, 0.95], ["jack", 0, 0.88, 9.0, -20.0, 0.8]],
	"xmas": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["house", -1, 0.36, 8.0, 85.0, 1.0], ["santa", 1, 0.40, 8.0, -80.0, 1.0], ["pile", 1, 0.70, 8.5, -85.0, 1.0], ["mug", -1, 0.68, 7.5, 80.0, 1.0], ["herd", -1, 0.52, 6.0, 0.0, 1.0], ["guard", 1, 0.55, 4.5, -90.0, 1.0], ["house", 0, 0.12, 9.0, 15.0, 0.9], ["guard", 0, 0.80, 6.0, -10.0, 1.0], ["pile", 0, 0.90, 9.0, -20.0, 0.85]],
}
## Ferne: [Modell, Anzahl, Abstand vom Rand ab, bis, kleinste und größte Größe, auch im Süden?]
const RING := {
	"jungle": [["far", 24, 34.0, 80.0, 0.9, 1.5, true], ["karst0", 11, 40.0, 150.0, 0.8, 1.5, true], ["karst1", 9, 30.0, 130.0, 0.8, 1.5, true], ["lily", 40, 3.0, 20.0, 0.8, 1.6, false]],
	"desert": [["dune", 26, 2.0, 60.0, 0.9, 1.7, true], ["butte0", 9, 40.0, 130.0, 0.8, 1.4, true], ["butte1", 8, 40.0, 140.0, 0.8, 1.4, true], ["arch", 7, 18.0, 60.0, 2.0, 3.6, false]],
	"cloud": [["tower0", 12, 40.0, 130.0, 0.8, 1.4, true], ["tower1", 13, 34.0, 120.0, 0.8, 1.4, true], ["heap1", 40, 3.0, 50.0, 1.5, 4.0, false], ["floater0", 7, 20.0, 70.0, 0.9, 1.6, true], ["floater1", 9, 12.0, 80.0, 0.9, 1.7, true], ["arch", 6, 24.0, 80.0, 2.0, 3.4, false]],
	"deep": [["reef0", 10, 8.0, 60.0, 0.7, 1.3, false], ["reef1", 9, 8.0, 70.0, 0.7, 1.2, false], ["mount", 18, 40.0, 110.0, 0.9, 1.6, true], ["kelp0", 60, 2.0, 40.0, 1.0, 1.7, false]],
	"dino": [["mesa", 15, 40.0, 130.0, 0.8, 1.5, true], ["volcano0", 5, 62.0, 130.0, 0.8, 1.2, true], ["volcano1", 5, 60.0, 140.0, 0.8, 1.2, true], ["wader", 6, 14.0, 46.0, 0.8, 1.3, false], ["arau1", 24, 4.0, 40.0, 1.0, 1.6, false]],
	"snow": [["peak0", 12, 62.0, 120.0, 0.7, 1.15, true], ["peak1", 13, 60.0, 150.0, 0.7, 1.2, true], ["berg0", 14, 12.0, 60.0, 0.6, 1.5, false], ["berg1", 12, 10.0, 60.0, 0.6, 1.4, false], ["floe", 46, 2.0, 40.0, 0.6, 1.6, false]],
	"spuk": [["hill0", 17, 44.0, 130.0, 0.8, 1.5, true], ["hill1", 11, 40.0, 120.0, 0.8, 1.4, true], ["buoy", 9, 10.0, 44.0, 0.9, 1.7, false], ["big0", 18, 4.0, 40.0, 1.0, 1.5, false]],
	"xmas": [["hill0", 17, 44.0, 130.0, 0.8, 1.5, true], ["hill1", 12, 40.0, 120.0, 0.8, 1.4, true], ["buoy", 9, 10.0, 44.0, 0.9, 1.7, false], ["big0", 24, 4.0, 40.0, 1.0, 1.6, false]],
}
const SWAY := ["palm", "palmlow", "treefern", "banana", "fern", "monstera", "bush", "bloom0", "bloom1", "bamboo", "edge", "mid", "kelp0", "kelp1", "kelplow", "fan", "grass", "bell", "starbloom", "anemone", "cycad", "bloom", "corn", "tuft"]

var park: Park
var land := ""
var low_mat := ShaderMaterial.new()          ## innen: duckt sich
var low_sway := ShaderMaterial.new()
var out_mat := ShaderMaterial.new()
var out_sway := ShaderMaterial.new()
var _fields := {}                            ## Vector2i -> {sig, nodes: {Modell -> MultiMeshInstance3D}}
var _todo: Array[Vector2i] = []
var _out: Array[Node3D] = []
var _track := {}                             ## Kacheln unter hohen Achterbahnstrecken
var _crouch := 0.0
var air: WildAir


func setup(p: Park) -> void:
	park = p
	land = Game.isle
	for m: ShaderMaterial in [low_mat, low_sway, out_mat, out_sway]:
		m.shader = preload("res://shaders/wild.gdshader")
		m.set_shader_parameter("tone", {"snow": Vector3(0.85, 0.88, 0.95), "cloud": Vector3(0.90, 0.89, 0.95)}.get(land, Vector3.ONE))
		m.set_shader_parameter("soft", 0.6 if land == "cloud" else 0.0)
	low_mat.set_shader_parameter("inner", 1.0)
	low_sway.set_shader_parameter("inner", 1.0)
	low_sway.set_shader_parameter("sway", 1.0)
	out_sway.set_shader_parameter("sway", 1.0)
	air = WildAir.new()
	add_child(air)
	park.changed.connect(refresh)
	(func() -> void:
		if park.outside:
			park.outside.changed.connect(refresh)
		refresh()).call_deferred()


static func has(l: String) -> bool:
	return INNER.has(l)


func _mesh(n: String) -> Mesh:
	return Catalog.mesh("wild_%s_%s" % [land, n])


# --- innen ---------------------------------------------------------------------------------------------------------

## Karte des ganzen Geländes, je Kachel ein Byte (siehe _kind, dazu 8 unter hoher Strecke). Sie wird Zeile für Zeile neu gelesen,
## damit das Spiel beim Bauen nicht ruckelt. Neu bepflanzt werden nur Felder, in denen sich etwas geändert hat.
const M := 3                                 ## Rand um jedes Feld
const S := FIELD + M * 2
const LEFT := -24 - M
const TOP := -36 - M
const WIDE := 84 + M * 2
const ROWS := 108 + M * 2
var _map := PackedByteArray()
var _row := ROWS

func refresh() -> void:
	_track = _tracks()
	if _map.is_empty():
		_map.resize(WIDE * ROWS)
	_row = maxi(0, Park.area.position.y - M - TOP)


## Kacheln, die Strecken freihalten: 1 hoch darüber (nichts Großes), 2 niedrig (gar nichts). Auch schon, während man zieht.
func _tracks() -> Dictionary:
	var o := {}
	for b in park.tracks():
		if b.track and (b.finished_track or b.editing):
			var t := b.track
			for i in range(0, t.pos.size(), 2):
				var q := t.pos[i]
				if q.y < 11.0:
					for d: Vector3 in [Vector3.ZERO, Vector3(1.3, 0, 0), Vector3(-1.3, 0, 0), Vector3(0, 0, 1.3), Vector3(0, 0, -1.3)]:
						var c := Park.cell_of(q + d)
						o[c] = maxi(int(o.get(c, 0)), 2 if q.y < 3.4 else 1)
	return o


## Beim Bauen folgt die Landschaft der Strecke sofort, ohne alles neu zu lesen.
var _late := 0.0
var _pull := false

func follow() -> void:
	_pull = true


func _follow() -> void:
	var was := _track
	_track = _tracks()
	if _row < ROWS or _map.is_empty():
		return
	var some := false
	for d: Dictionary in [was, _track]:
		for c: Vector2i in d:
			if was.get(c, 0) != _track.get(c, 0):
				var x := c.x - LEFT
				var y := c.y - TOP
				if x >= 0 and x < WIDE and y >= 0 and y < ROWS:
					_map[y * WIDE + x] = _byte(c)
					some = true
	if some:
		_changed()


func _byte(c: Vector2i) -> int:
	var k := _kind(c)
	var t: int = _track.get(c, 0)
	return 3 if t == 2 and k == 0 else k + (8 if t > 0 else 0)


func _scan() -> void:
	var y := _row + TOP
	for x in WIDE:
		var c := Vector2i(x + LEFT, y)
		_map[_row * WIDE + x] = _byte(c)
	_row += 1
	if _row == ROWS:
		_changed()


func _changed() -> void:
	var a := Park.area
	for y in range(floori(float(a.position.y) / FIELD), 6):
		var x0: float = minf(a.position.x, -16.0) if y > 2 else float(a.position.x)          # vor dem Tor ist die Insel breiter als der kleine Park
		var x1: float = maxf(a.end.x, 56.0) if y > 2 else float(a.end.x)
		for x in range(floori(x0 / FIELD), ceili(x1 / FIELD)):
			var f := Vector2i(x, y)
			if not f in _todo and (not _fields.has(f) or _fields[f].sig != _sig(f)):
				_todo.push_back(f)


func _sig(f: Vector2i) -> PackedByteArray:
	var o := PackedByteArray()
	var at := (f.y * FIELD - M - TOP) * WIDE + f.x * FIELD - M - LEFT
	for y in S:
		o.append_array(_map.slice(at + y * WIDE, at + y * WIDE + S))
	return o


func all_now() -> void:
	while _row < ROWS:
		_scan()
	while not _todo.is_empty():
		_field(_todo.pop_front())


func _process(dt: float) -> void:
	_late -= dt
	if _pull and _late <= 0.0:
		_pull = false
		_late = 0.2
		_follow()
	if _row < ROWS:
		for i in mini(3, ROWS - _row):
			_scan()
	elif not _todo.is_empty():
		for i in (3 if _building else 1):
			if not _todo.is_empty():
				_field(_todo.pop_front())
	_crouch = move_toward(_crouch, 1.0 if _building else 0.0, dt * 3.0)
	RenderingServer.global_shader_parameter_set("crouch", _crouch)


var _building := false

## Beim Bauen duckt sich alles, damit man die Felder sieht.
func duck(on: bool) -> void:
	_building = on


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("crouch", 0.0)


func _kind(c: Vector2i) -> int:      # 0 frei, 1 Weg, 2 bebaut, 3 kleine Deko
	if c.y >= 40:                    # Vorplatz
		return _front(c)
	if not Park.inside(c):
		return 0
	if park.is_path(c):
		return 1
	if park.themes.near(Vector2(c) + Vector2(0.5, 0.5)) != null:
		return 2
	var b := park.building_at(c)
	if b == null:
		return 2 if park.low.has(c) else 0
	return 3 if b.id in ["tree", "pine", "lamp", "lantern", "bench", "bin", "flowers", "palm", "hedge", "flag", "mushroom", "gnome"] else 2


## Freies Land vor dem Tor? Straßen, Gehwege, Bauplätze und das Ufer bleiben frei.
func _front(c: Vector2i) -> int:
	var p := Park.pos_of(c)
	if absf(p.x) < 9.5 and p.z < 48.0 or absf(p.x) < 4.5:
		return 2
	if Island.edge(p.x, p.z, Island.shape(Park.land)) < 7.0:
		return 2
	var out := park.outside
	var q := Outside.field(p)
	if out and out.on(q) and p.z > 45.0 and (out.at(q) != Outside.GRASS or out.site_at(q) != null or out.plaza(q)):
		return 2
	return 2 if absf(p.z - Outside.ROAD) < 5.0 and p.x > 50.0 else 0


func _open(c: Vector2i) -> bool:             ## gehört dieses Feld zum bewachsenen Gelände?
	return Park.inside(c) or c.y >= 40 and _front(c) == 0


func _field(f: Vector2i) -> void:
	var sig := _sig(f)
	if _fields.has(f) and _fields[f].sig == sig:
		return
	var room := PackedInt32Array()        # freie Felder ringsum, je Kachel
	for y in FIELD:
		for x in FIELD:
			var r := M
			for dy in range(-M, M + 1):
				for dx in range(-M, M + 1):
					if sig[(y + M + dy) * S + x + M + dx] % 8 != 0:
						r = mini(r, maxi(absi(dx), absi(dy)) - 1)
			room.push_back(r if _open(f * FIELD + Vector2i(x, y)) else -1)
	var lists := {}
	var taken: Array[Vector3] = []
	var rng := RandomNumberGenerator.new()
	for e: Array in INNER[land]:
		rng.seed = hash([f, e[0]])
		var l := []
		for i in int(e[1]):
			var c := Vector2i(rng.randi() % FIELD, rng.randi() % FIELD)
			var o := Vector3(rng.randf_range(-0.85, 0.85), 0, rng.randf_range(-0.85, 0.85))
			var yaw := rng.randf() * TAU
			var big := rng.randf()
			var luck := rng.randf()
			var free: int = room[c.y * FIELD + c.x]
			if free < maxi(0, int(e[2])) or e[6] and sig[(c.y + M) * S + c.x + M] >= 8:
				continue
			var p := Park.pos_of(f * FIELD + c) + o * (1.0 if free > 0 else 0.55)
			if p.z > 40.0 and e[6] and (absf(p.x) < 16.0 or e[0] == "mid"):
				continue                   # das Tor bleibt gut zu sehen
			var patch := sin(p.x * 0.21 + sin(p.z * 0.16) * 1.6) * cos(p.z * 0.19 + 1.0) * 0.5 + 0.5
			if luck > lerpf(1.0, patch, float(e[5]) * 1.6):
				continue
			var s := lerpf(e[3], e[4], big) * (0.72 if free == 0 else 1.0)
			var wide := s * _girth(e[0])
			if taken.any(func(t: Vector3) -> bool: return Vector2(t.x - p.x, t.z - p.z).length() < (t.y + wide) * 0.62):
				continue
			taken.push_back(Vector3(p.x, wide, p.z))
			l.push_back(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * lerpf(0.85, 1.15, luck), s)), p))
		lists[e[0]] = l
	if HEM.has(land):
		rng.seed = hash(f)
		for y in FIELD:
			for x in FIELD:
				if room[y * FIELD + x] < 0 or not sig[(y + M) * S + x + M] % 8 in [0, 3]:
					continue
				var m := Park.pos_of(f * FIELD + Vector2i(x, y))
				for d: Vector2i in Park.DIRS:
					var o: int = sig[(y + M + d.y) * S + x + M + d.x] % 8
					if o in [1, 2]:
						var n: String = HEM[land][o - 1]
						var s := rng.randf_range(0.85, 1.15)
						var q := m + Vector3(d.x, 0, d.y) * 0.98
						(lists.get_or_add(n, []) as Array).push_back(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)).scaled_local(Vector3(1.0, s, s)), q))
	if not _fields.has(f):
		_fields[f] = {"nodes": {}}
	var rec: Dictionary = _fields[f]
	rec.sig = sig
	for n: String in rec.nodes:
		if not lists.has(n):
			lists[n] = []
	for n: String in lists:
		var l: Array = lists[n]
		if l.is_empty() and not rec.nodes.has(n):
			continue
		if not rec.nodes.has(n):
			rec.nodes[n] = _multi(_mesh(n), low_sway if n in SWAY else low_mat, false)
		l.shuffle()
		_fill(rec.nodes[n], l)
	detail(Look.level)


## Wie breit steht es ungefähr? Halbmesser bei Größe 1
func _girth(n: String) -> float:
	return {"mid": 1.6, "palmlow": 1.0, "treefern": 1.2, "banana": 1.1, "log": 2.0, "rafflesia": 1.0, "saguaro": 1.3, "palm": 0.9, "hoodoo": 2.4, "ripple0": 1.7, "ripple1": 1.7, "stone": 1.1, "jar": 1.0, "pear": 0.9, "aloe": 0.8, "barrel": 0.9, "grass": 0.35, "bow": 5.0, "floss0": 2.4, "lolly": 1.2, "moonlamp": 1.2, "cane": 0.7, "heap0": 2.6, "crystal": 0.6, "shroom": 0.9, "flosslow": 0.9, "bell": 0.7,
		"vent": 2.0, "clam": 1.6, "table": 1.3, "garden0": 1.1, "garden1": 1.1, "garden2": 1.1, "fan": 0.9, "tubes": 0.7, "brain": 1.0, "anemone": 0.7, "kelplow": 0.3, "drift0": 1.5, "drift1": 1.4, "bump": 0.8, "pond": 2.6, "icebig": 2.0, "fir1": 2.2, "man": 1.4, "rock": 1.4, "firlow": 0.9, "ice": 0.8, "bush": 0.9, "monstera": 0.75, "fern": 0.7, "basalt": 1.4, "horsetail": 1.0, "cycad": 1.0, "spring": 1.9, "nest": 1.1, "skull": 0.8, "bones": 0.9, "track": 1.4, "crack": 1.1, "bloom": 0.5}.get(n, 0.6)


## Je nach Grafikstufe weniger Pflanzen und kürzere Sicht.
func detail(q: int) -> void:
	for r: Dictionary in _fields.values():
		for n: String in r.nodes:
			var mi: MultiMeshInstance3D = r.nodes[n]
			var tall := n in ["mid", "palmlow", "treefern", "banana", "icebig", "fir1", "man", "berm", "saguaro", "palm", "hoodoo", "bow", "floss0", "lolly", "moonlamp", "cane", "vent", "basalt", "horsetail", "cycad"]
			mi.multimesh.visible_instance_count = -1 if q > 1 or tall else mi.multimesh.instance_count * [35, 55][q] / 100
			mi.visibility_range_end = 0.0 if tall else [45.0, 70.0, 130.0, 210.0][q]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if tall and q > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if air:
		air.detail(q)


func _multi(mesh: Mesh, mat: Material, shadow: bool) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _fill(n: MultiMeshInstance3D, list: Array) -> void:
	n.multimesh.instance_count = 0
	n.multimesh.instance_count = list.size()
	for i in list.size():
		n.multimesh.set_instance_transform(i, list[i])


# --- außen und in der Ferne ----------------------------------------------------------------------------------------

## Alles rund um den Park für diese Inselgröße hinstellen. Gibt die Knoten zurück, die beim Wachsen versinken.
func settle(l: int) -> void:
	for n in _out:
		n.queue_free()
	_out.clear()
	var sh := Island.shape(l)
	var g := Island.GROW[l] * 2.0
	var half := 40.0 + g                       # Zaun links und rechts, hinten bei -40 - 2 g
	var back := -40.0 - g * 2.0
	var grow := (half * 2.0 + 80.0) * (40.0 - back + 40.0) / (160.0 * 120.0)
	var rng := RandomNumberGenerator.new()
	var keep: Array[Vector3] = []              # x, z, Halbmesser der Schaustücke
	for e: Array in SHOW[land]:
		var p := Vector3(lerpf(-half + 4.0, half - 4.0, e[2]), 0, back - float(e[3])) if e[1] == 0 else Vector3(float(e[1]) * (half + float(e[3])), 0, lerpf(back, 34.0, e[2]))
		p.y = -0.4 if e[0] in ["cliff"] else Island.height(p.x, p.z, l, sh) - 0.25
		var mi := MeshInstance3D.new()
		mi.mesh = _mesh(e[0])
		mi.material_override = out_mat
		mi.position = p
		mi.rotation.y = deg_to_rad(e[4])
		mi.scale = Vector3.ONE * float(e[5]) * (1.0 + (g / 60.0 if e[0] == "cliff" else 0.0))
		add_child(mi)
		_out.push_back(mi)
		if e[0] == "cliff":
			_backdrop(mi)
		else:
			keep.push_back(Vector3(p.x, p.z, 4.6 * float(e[5])))
	var spots := {}                            # grobes Raster gegen Gedränge
	for e: Array in OUTER[land]:
		rng.seed = hash([e[0], "out"])
		var chunks := {}
		var want := int(int(e[1]) * grow)
		var tries := 0
		while want > 0 and tries < int(e[1]) * grow * 14.0:
			tries += 1
			var x := rng.randf_range(-half - 40.0, half + 40.0)
			var z := rng.randf_range(back - 46.0, 45.0)
			var s := rng.randf_range(e[2], e[3])
			var yaw := rng.randf() * TAU
			var q := maxf(absf(x) - half, back - z)
			if q < float(e[4]) or q > float(e[5]) or z > 40.5 and absf(x) < 63.0 or Island.edge(x, z, sh) < 3.0:
				continue
			if z < back - 13.0 and absf(x) < 40.0 * (1.0 + g / 60.0) and e[0] in ["giant0", "giant1", "palm", "mid", "bamboo", "fir0", "fir1", "icebig"]:
				continue                       # freier Blick auf die Felswand
			if keep.any(func(k: Vector3) -> bool: return Vector2(k.x - x, k.y - z).length() < k.z + float(e[6]) * 0.4):
				continue
			var cell := Vector2i(floori(x / 3.0), floori(z / 3.0))
			var tight := false
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					for o: Vector3 in spots.get(cell + Vector2i(dx, dy), []):
						if Vector2(o.x - x, o.y - z).length() < minf(o.z, float(e[6]) * s):
							tight = true
			if tight:
				continue
			(spots.get_or_add(cell, []) as Array).push_back(Vector3(x, z, float(e[6]) * s))
			var t := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * rng.randf_range(0.88, 1.18), s)), Vector3(x, Island.height(x, z, l, sh) - float(e[7]) - 0.05, z))
			var chunk := Vector2i(floori(x / 52.0), floori(z / 52.0))
			(chunks.get_or_add(chunk, []) as Array).push_back(t)
			want -= 1
		for c: Vector2i in chunks:
			var mi := _multi(_mesh(e[0]), out_sway if e[0] in SWAY else out_mat, float(e[6]) > 1.5)
			_fill(mi, chunks[c])
			mi.visibility_range_end = 150.0 + g if float(e[6]) < 1.5 else 0.0
			_out.push_back(mi)
	for e: Array in RING[land]:
		rng.seed = hash([e[0], "ring"])
		var parts := {}
		for i in int(e[1]):
			var a := TAU * (i + rng.randf_range(-0.35, 0.35)) / int(e[1]) + hash(e[0]) % 7
			var d := Vector2.from_angle(a)
			var r := 30.0
			while Island.edge(d.x * r, d.y * r + sh.z, sh) > 0.0:
				r += 2.0
			r += rng.randf_range(e[2], e[3])
			var s := rng.randf_range(e[4], e[5])
			var p := Vector3(d.x * r, World.SEA, d.y * r + sh.z)
			if e[0] in ["far", "peak0", "peak1", "dune", "butte0", "butte1", "tower0", "tower1", "mount"]:
				r += 16.0
				p = Vector3(d.x * r, World.SEA, d.y * r + sh.z)
			if p.z > 34.0:                     # Straße im Osten, Fähre und Hafen im Süden bleiben frei
				if not e[6]:
					continue
				p.x += signf(p.x) * 30.0
				p.z += 120.0 if absf(p.x) < 150.0 else 0.0
				if p.z < 118.0 and p.x > 0.0:
					p.z = 128.0 + 30.0 * s
			if str(e[0]).begins_with("floater"):
				p.y = 12.0 + 24.0 * rng.randf()
			elif e[0] == "dune":
				p.y -= 0.6
			var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.85, 1.2), s)), p)
			(parts.get_or_add(int(floorf((a + TAU) / TAU * 6.0)) % 6, []) as Array).push_back(t)
		for c: int in parts:
			var mi := _multi(_mesh(e[0]), out_mat, false)
			_fill(mi, parts[c])
			_out.push_back(mi)
	air.settle(l)


## Was sich an der großen Kulisse bewegt
func _backdrop(at: Node3D) -> void:
	if land in ["jungle", "snow", "cloud", "dino", "spuk", "xmas"]:
		var f := MeshInstance3D.new()
		f.mesh = _mesh("fall")
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/fall.gdshader")
		if land == "dino":                     # zähe, glühende Lava
			m.set_shader_parameter("low", Color("f04a10"))
			m.set_shader_parameter("high", Color("ffd24a"))
			m.set_shader_parameter("speed", 0.16)
			m.set_shader_parameter("glows", 1.0)
		elif land == "spuk":                   # grüner Schleim aus den Hexenkesseln
			m.set_shader_parameter("low", Color("6fb82a"))
			m.set_shader_parameter("high", Color("dcff86"))
			m.set_shader_parameter("speed", 0.20)
			m.set_shader_parameter("glows", 0.5)
		elif land == "xmas":                   # warmer Kakao
			m.set_shader_parameter("low", Color("8a5230"))
			m.set_shader_parameter("high", Color("e2b48a"))
			m.set_shader_parameter("speed", 0.24)
			m.set_shader_parameter("glows", 0.25)
		f.material_override = m if land != "snow" else out_mat
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		at.add_child(f)


func nodes() -> Array[Node3D]:
	return _out
