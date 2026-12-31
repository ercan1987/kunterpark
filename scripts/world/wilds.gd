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
const LEFT := -36 - M
const TOP := -72 - M
const WIDE := 108 + M * 2
const ROWS := 144 + M * 2
var _map := PackedByteArray()
var _row := ROWS

func refresh() -> void:
	_track = _tracks()
	if _map.is_empty():
		_map.resize(WIDE * ROWS)
		_map.fill(4)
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
	var a := 0 if y >= 40 else Park.area.position.x - LEFT          # links und rechts vom Park ist alles draußen (4)
	var b := WIDE if y >= 40 else Park.area.end.x - LEFT
	for x in range(a, b):
		_map[_row * WIDE + x] = _byte(Vector2i(x + LEFT, y))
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


func _kind(c: Vector2i) -> int:      # 0 frei, 1 Weg, 2 bebaut, 3 kleine Deko, 4 draußen
	if c.y >= 40:                    # Vorplatz
		return _front(c)
	if not Park.inside(c):
		return 4                     # hinter dem Zaun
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
		return 4                     # Ufer: frei, aber ohne Saum
	var out := park.outside
	var q := Outside.field(p)
	if out and out.on(q) and p.z > 45.0 and (out.at(q) != Outside.GRASS or out.site_at(q) != null or out.plaza(q)):
		return 2
	return (2 if out and out.road > 0 else 4) if absf(p.z - Outside.ROAD) < 5.0 and p.x > 50.0 else 0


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
	var taken := []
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
			o *= 1.0 if free > 0 else 0.55
			var p := Park.pos_of(f * FIELD + c) + o
			if p.z > 40.0 and e[6] and (absf(p.x) < 16.0 or e[0] == "mid"):
				continue                   # das Tor bleibt gut zu sehen
			var patch := sin(p.x * 0.21 + sin(p.z * 0.16) * 1.6) * cos(p.z * 0.19 + 1.0) * 0.5 + 0.5
			if luck > lerpf(1.0, patch, float(e[5]) * 1.6):
				continue
			var s := lerpf(e[3], e[4], big) * (0.72 if free == 0 else 1.0)
			var m := size(e[0])
			var gap := minf(2.0 * free + 1.0 - maxf(absf(o.x), absf(o.z)), absf(p.z - 40.3) if absf(p.x) < 64.0 + 40.0 else INF) + (0.25 if m[2] < 1.6 else 0.0)
			s = minf(s, gap / float(m[0]))     # ragt nicht auf Wege, in Häuser oder durch den Zaun
			if s < float(e[3]) * 0.55:
				continue
			var me := _me(e[0], s)
			if taken.any(func(t: Array) -> bool: return Vector2(t[0] - p.x, t[1] - p.z).length() < apart(me, t[2])):
				continue
			taken.push_back([p.x, p.z, me])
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
	if OS.is_debug_build():
		n.set_meta("list", list)               # für die Prüfung ohne Bild (free landpruef)


# --- außen und in der Ferne ----------------------------------------------------------------------------------------

## Flache Hügel aus demselben Stoff wie der Boden: dürfen ineinander übergehen und legen sich an den Hang
const MOUND := ["ripple0", "ripple1", "drift0", "drift1", "bump", "heap0", "heap1", "leaves"]
## Liegt flach auf dem Boden
const FLAT := ["crack", "track", "drop", "pond", "spring", "leaves", "bones", "rafflesia"]
const G := 6.0                               ## Raster gegen Gedränge

var _spots := {}


func size(n: String) -> Array:
	return WildSize.T["wild_%s_%s" % [land, n]]


## Maße eines Dings in dieser Größe: [Fuß, Krone, Höhe, Hügel?, flach?, Modell, Halbmesser bis Kopfhöhe]
func _me(n: String, s: float) -> Array:
	var m := size(n)
	return [m[0] * s, m[1] * s, m[2] * s, n in MOUND, n in FLAT, n, m[5] * s]


## Wie weit müssen zwei Dinge mindestens auseinander stehen?
static func apart(a: Array, b: Array) -> float:
	if a[3] and b[3]:
		return (a[0] + b[0]) * 0.42
	if a[3] or b[3]:                         # nichts verschwindet in einem Hügel, nur Bäume stehen darin
		var m: Array = a if a[3] else b
		var o: Array = b if a[3] else a
		return m[0] * 0.55 if o[2] > m[2] * 3.0 else m[0] * 0.85 + o[0] * 0.8
	var up := maxf(a[6] * 0.9 + b[0], b[6] * 0.9 + a[0])      # niemand steht in den unteren Zweigen
	return maxf(up, (a[1] + b[1]) * 0.6) if a[2] > 2.6 and b[2] > 2.6 else up


## Wäre hier Platz? Merkt sich den Platz gleich.
func _take(x: float, z: float, me: Array, own := 0.0) -> bool:
	var c := Vector2i(floori(x / G), floori(z / G))
	var far := ceili((me[1] + 9.0) / G)
	for dy in range(-far, far + 1):
		for dx in range(-far, far + 1):
			for o: Array in _spots.get(c + Vector2i(dx, dy), []):
				var d := Vector2(o[0] - x, o[1] - z).length()
				if d < (maxf(own, apart(me, o[2])) if o[2][5] == me[5] else apart(me, o[2])):
					return false
	(_spots.get_or_add(c, []) as Array).push_back([x, z, me])
	return true


## So hinstellen, dass kein Teil schwebt. Flaches neigt sich mit dem Hang, alles andere steht aufrecht.
## Leer, wenn es am Hang zu tief im Boden verschwinden würde.
func stand(n: String, x: float, z: float, s: float, tall: float, yaw: float, deep: float) -> Array:
	var me := size(n)
	var b := Basis(Vector3.UP, yaw)
	var h: float = me[2] * s * tall
	var tilt := 1.0 if n in MOUND or n in FLAT else 0.0 if h > 2.6 else 0.7
	if tilt > 0.0:
		var r := clampf(me[0] * s * 0.7, 0.6, 5.0)
		var up := Vector3(Island.floor_at(x - r, z, _l) - Island.floor_at(x + r, z, _l), 2.0 * r, Island.floor_at(x, z - r, _l) - Island.floor_at(x, z + r, _l)).normalized()
		up = Vector3.UP.lerp(up, tilt).normalized()
		b = Basis(Quaternion(Vector3.UP, up)) * b
	b = b * Basis.from_scale(Vector3(s, s * tall, s))
	var lo := INF
	var hi := -INF
	for p: Vector3 in me[3]:
		var q := b * p
		var y := Island.floor_at(x + q.x, z + q.z, _l) - q.y
		lo = minf(lo, y)
		if p.y > -0.25:
			hi = maxf(hi, y)
	if lo == INF:
		lo = Island.floor_at(x, z, _l)
		hi = lo
	if hi - lo > maxf(0.25, h * (0.8 if n in MOUND else 0.35)):
		return []
	if tilt == 1.0:                          # Flaches darf ein paar Zentimeter ausgleichen, sonst verschwindet es
		return [Transform3D(b, Vector3(x, (lo + hi) * 0.5 - minf(deep, h * 0.15), z))]
	return [Transform3D(b, Vector3(x, lo - deep - 0.03, z))]


var _l := 0

## Alles rund um den Park für diese Inselgröße hinstellen. Gibt die Knoten zurück, die beim Wachsen versinken.
func settle(l: int) -> void:
	for n in _out:
		n.queue_free()
	_out.clear()
	_l = l
	_spots.clear()
	var sh := Island.shape(l)
	var g := Island.GROW[l] * 2.0
	var half := 40.0 + g                       # Zaun links und rechts, hinten bei -40 - 2 g
	var back := -40.0 - g * 2.0
	var grow := (half * 2.0 + 80.0) * (40.0 - back + 40.0) / (160.0 * 120.0)
	var rng := RandomNumberGenerator.new()
	var shows := Showplace.spots(land, l)
	for d: Dictionary in shows:
		_show(d.n, d.pos + Vector3.UP * (Island.floor_at(d.at.x, d.at.y, l) - 0.12), d.yaw, d.s)
	var rock := Showplace.wall(land, l)
	var cliff := _show("cliff", Vector3(0, -0.12, rock.z), 0.0, 1.0)
	cliff.scale = rock.scale
	_backdrop(cliff)
	for e: Array in OUTER[land]:
		rng.seed = hash([e[0], "out"])
		var chunks := {}
		var want := int(int(e[1]) * grow)
		var tries := 0
		var m := size(e[0])
		while want > 0 and tries < int(e[1]) * grow * 16.0:
			tries += 1
			var x := rng.randf_range(-half - 40.0, half + 40.0)
			var z := rng.randf_range(back - 46.0, 45.0)
			var s := rng.randf_range(e[2], e[3])
			var yaw := rng.randf() * TAU
			var tall := rng.randf_range(0.88, 1.18)
			var foot: float = m[0] * s
			var crown: float = m[1] * s
			var q := maxf(absf(x) - half, back - z)
			if q < maxf(e[4], maxf(m[5] * s + 0.6, crown - 0.6)) or q > float(e[5]) or z > 40.5 - foot and absf(x) < 63.0 + foot or Island.edge(x, z, sh) < 2.5 + float(m[5]) * s:
				continue
			if z < back - 13.0 and absf(x) < 40.0 * (1.0 + g / 60.0) and e[0] in ["giant0", "giant1", "palm", "mid", "bamboo", "fir0", "fir1", "icebig"]:
				continue                       # freier Blick auf die Felswand
			if z - foot < Showplace.face(rock, x):
				continue                       # steckt in der Felswand
			var room := foot + 0.4 if m[2] * s < 2.6 else maxf(m[5] * s, crown * 0.75) + 0.6
			if shows.any(func(d: Dictionary) -> bool: return Showplace.dist(d, x, z) < room):
				continue
			var t := stand(e[0], x, z, s, tall, yaw, e[7])
			if t.is_empty() or not _take(x, z, _me(e[0], s), float(e[6]) * s):
				continue
			var chunk := Vector2i(floori(x / 52.0), floori(z / 52.0))
			(chunks.get_or_add(chunk, []) as Array).push_back(t[0])
			want -= 1
		for c: Vector2i in chunks:
			var mi := _multi(_mesh(e[0]), out_sway if e[0] in SWAY else out_mat, float(e[6]) > 1.5)
			_fill(mi, chunks[c])
			mi.visibility_range_end = 150.0 + g if float(e[6]) < 1.5 else 0.0
			_out.push_back(mi)
	_spots.clear()
	for e: Array in RING[land]:
		rng.seed = hash([e[0], "ring"])
		var parts := {}
		var m := size(e[0])
		for i in int(e[1]):
			var a := TAU * (i + rng.randf_range(-0.35, 0.35)) / int(e[1]) + hash(e[0]) % 7
			var far := rng.randf_range(e[2], e[3])
			var s := rng.randf_range(e[4], e[5])
			var tall := rng.randf_range(0.85, 1.2)
			var yaw := rng.randf() * TAU
			var high := rng.randf()
			var d := Vector2.from_angle(a)
			var r := 30.0
			while Island.edge(d.x * r, d.y * r + sh.z, sh) > 0.0:
				r += 2.0
			var fly := str(e[0]).begins_with("floater")
			var wide: float = m[0] * s
			var p := Vector3.INF
			for k in 14:                       # weiter hinaus, bis Insel, Brücke, Fähre, Gleis und Nachbarn frei sind
				var f := r + maxf(far, wide + 3.0) + k * maxf(6.0, wide * 0.45)
				var q := Vector3(d.x * f, World.SEA, d.y * f + sh.z)
				if (e[6] or q.z < 34.0) and (_clear(q, wide, sh, rock) or fly) and _take(q.x, q.z, [wide * (0.62 if wide > 18.0 else 0.9), wide, 0.0, false, false, e[0], 0.0]):
					p = q
					break
				if not e[6] and q.z > 34.0:
					break
			if p == Vector3.INF:
				continue
			if fly:
				p.y = 12.0 + 24.0 * high
			elif e[0] == "dune":
				p.y -= 0.6
			var t := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * tall, s)), p)
			(parts.get_or_add(int(floorf((a + TAU) / TAU * 6.0)) % 6, []) as Array).push_back(t)
		for c: int in parts:
			var mi := _multi(_mesh(e[0]), out_mat, false)
			_fill(mi, parts[c])
			_out.push_back(mi)
	_spots.clear()
	air.settle(l)


func _show(n: String, p: Vector3, yaw: float, s: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh(n)
	mi.material_override = out_mat
	mi.position = p
	mi.rotation.y = yaw
	mi.scale = Vector3.ONE * s
	add_child(mi)
	_out.push_back(mi)
	return mi


## Liegt die Kulisse nirgends im Weg: Insel, Felswand, Brücke mit Tunnelberg, Fahrrinne der Fähre, Hafen und Bahngleis im Süden?
static func _clear(p: Vector3, wide: float, sh: Vector3, rock: Dictionary) -> bool:
	for k in 8:
		var q := Vector2(p.x, p.z) + Vector2.from_angle(TAU * k / 8.0) * wide
		if Island.edge(q.x, q.y, sh) > -1.0:
			return false
	var r: Rect2 = WildSize.WALL[rock.n]           # die Felswand hinten
	if p.x > r.position.x * rock.scale.x - wide * 0.7 and p.x < r.end.x * rock.scale.x + wide * 0.7 and p.z > r.position.y * rock.scale.z + rock.z - wide * 0.7 and p.z < 0.0:
		return false
	if p.x > 40.0 and absf(p.z - Outside.ROAD) < 9.0 + wide or Vector2(p.x - Outside.FAR - 10.0, p.z - Outside.ROAD).length() < 40.0 + wide * 0.8:
		return false
	if p.x > -40.0 - wide and p.x < 210.0 + wide and absf(p.z - 107.0 - 0.12 * absf(p.x)) < 11.0 + wide:
		return false
	return absf(p.x) > 66.0 + wide or p.z < 40.0 or p.z > 320.0 + wide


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
