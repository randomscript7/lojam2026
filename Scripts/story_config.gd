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
const FLOOR_NOTE_TEXT: String = "Hide it, or this is all for nothing."

## Shown on the Souls Lost plaque at the start of every round.
## Every death or call-in advances to the next victim in this list.
const VICTIMS: Array[Dictionary] = [
	{"name": "Bruce Mercer", "date": "October 14, 2001"},
	{"name": "Fiona Brown", "date": "March 3, 2002"},
	{"name": "Mohammed Light", "date": "November 9, 2002"},
	{"name": "Clara Jackson", "date": "July 9, 2003"},
	{"name": "Skylar Whitehead", "date": "February 18, 2004"},
	{"name": "Jessie Markam", "date": "May 27, 2004"},
	{"name": "Margit Turner", "date": "September 5, 2004"},
	{"name": "Simu Li", "date": "December 12, 2004"},
	{"name": "Sasha Kowalski", "date": "August 30, 2005"},
	{"name": "Zander Hayes", "date": "April 16, 2006"},
]

## Shown on the Souls Lost plaque when the player chooses "Call in".
## Each headline adds `deaths` to the death toll before the round restarts.
const HEADLINES: Array[Dictionary] = [
	{
		"headline": "BREAKING: TWELVE FOUND DEAD IN HOTEL ELEVATOR -- POLICE BAFFLED",
		"deaths": 12,
	},
	{
		"headline": "SEVEN KILLED IN PILE-UP ON THE 401 -- FOUL PLAY SUSPECTED",
		"deaths": 7,
	},
	{
		"headline": "GAS LEAK AT EASTSIDE APARTMENT COMPLEX, SIXTEEN BODIES IDENTIFIED",
		"deaths": 16,
	},
	{
		"headline": "MASS POISONING AT LOCAL SOUP KITCHEN LEAVES FOURTEEN DEAD, NO LEADS",
		"deaths": 14,
	},
	{
		"headline": "TRAGEDY AT CHILDREN'S HOSPITAL: EXPLOSION CLAIMS TWENTY-SEVEN LIVES",
		"deaths": 27,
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
