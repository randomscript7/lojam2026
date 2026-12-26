class_name StoryConfig
extends RefCounted

## Editable configuration for victims (name + date), call-in newspaper headlines,
## and the note hidden beneath the loose floorboard.
## Add, remove, or edit entries freely — the game handles any number of victims/call-ins.

const STARTING_DEATH_TOLL: int = 3

## Text shown in the top box of the phone call prompt.
const CALL_OFFER_TEXT: String = "You're offered your freedom, but only in exchange for a favour."

## Red text replacing the top box when the player clicks "Refuse".
const CALL_REFUSE_TEXT: String = "Then rot."

## Text shown in red when clicking the yellow note under the loose floorboard:
## Subtitle displays: "It reads: <FLOOR_NOTE_TEXT>"
const FLOOR_NOTE_TEXT: String = "Don't trust the phone. Hide everything under the mattress."

## Shown on the Souls Lost plaque at the start of every round.
## Every death or call-in advances to the next victim in this list.
const VICTIMS: Array[Dictionary] = [
	{"name": "Alex Mercer", "date": "October 14, 1998"},
	{"name": "Elena Vance", "date": "March 3, 2001"},
	{"name": "Marcus Thorne", "date": "November 22, 2004"},
	{"name": "Clara Okafor", "date": "July 9, 2007"},
	{"name": "Daniel Cho", "date": "February 18, 2010"},
	{"name": "Hannah Reyes", "date": "September 27, 2013"},
	{"name": "Owen Gallagher", "date": "May 5, 2016"},
	{"name": "Priya Nair", "date": "December 12, 2019"},
	{"name": "Lucas Kowalski", "date": "August 30, 2022"},
	{"name": "Maya Lindqvist", "date": "April 16, 2025"},
]

## Shown on the Souls Lost plaque when the player chooses "Call in".
## Each headline adds `deaths` to the death toll before the round restarts.
const HEADLINES: Array[Dictionary] = [
	{
		"headline": "BREAKING: TEN FOUND DEAD IN DOWNTOWN BLACKOUT — POLICE BAFFLED",
		"deaths": 10,
	},
	{
		"headline": "TRAGEDY ON ROUTE 9: TEN PASSENGERS KILLED IN MYSTERIOUS CRASH",
		"deaths": 10,
	},
	{
		"headline": "GAS LEAK CLAIMS TEN LIVES AT EASTSIDE APARTMENT COMPLEX",
		"deaths": 10,
	},
	{
		"headline": "MASS POISONING AT LOCAL DINER LEAVES TEN DEAD, ZERO LEADS",
		"deaths": 10,
	},
	{
		"headline": "WAREHOUSE FIRE TURNS FATAL: TEN VICTIMS IDENTIFIED",
		"deaths": 10,
	},
]


static func get_victim(index: int) -> Dictionary:
	if index >= 0 and index < VICTIMS.size():
		return VICTIMS[index]
	var extra_num: int = index + 1
	var fallback_year: int = 2026 + (index - VICTIMS.size())
	return {
		"name": "Victim #%d" % extra_num,
		"date": "Unknown Date, %d" % fallback_year,
	}


static func get_headline(index: int) -> Dictionary:
	if HEADLINES.is_empty():
		return {
			"headline": "TEN MORE DEAD AS KILLER STRIKES AGAIN",
			"deaths": 10,
		}
	return HEADLINES[posmod(index, HEADLINES.size())]
