extends RefCounted

var intro: Array = [
	["Constantinople", "28 May 1453. The last evening of the siege."],
	["Leon", "My brother taught me to lie to the man who brought the bread."],
	["Nikos", "How many in this house, Leon?"],
	["Leon", "Three. You, me and a little sister who was always too ill to come to the door."],
	["Leon", "For six winters we ate her share."],
	["Leon", "Tonight Nikos sold three houses of our Brotherhood. My master has sent for me."],
]

var steps: Array = [
	{
		"title": "An Empty Place", "chapter": "Bread Money",
		"goal": "Meet Master Markos on the roof to the north",
		"pos": Vector3(0, 8, 24), "type": "talk", "npc": "mentor",
		"lines": [
			["Markos", "Take your brother's place beside me. I can't look at the gap."],
			["Leon", "Who bought the houses?"],
			["Markos", "The Red Scales. They weigh out our flour. Now they want to sell passage through our sea gate."],
			["Markos", "Nikos gave them the addresses of all three gatekeepers. Go to the first house. Find Petros."],
			["Leon", "And if I find Nikos?"],
			["Markos", "You're nineteen. You've killed six men for me. I wish I could ask someone else."],
		],
	},
	{
		"title": "Still Warm", "chapter": "Bread Money",
		"goal": "Search the roof of the first house",
		"pos": Vector3(-24, 5, 24), "type": "inspect",
		"lines": [
			["Leon", "Petros. Oh, old man. You kept your good coat for Easter."],
			["Leon", "He's got a scrap of red wool in his fist. The man running south has half a sleeve."],
		],
	},
	{
		"title": "Red Wool", "chapter": "Bread Money",
		"goal": "Kill the Scales runner in the south lane",
		"pos": Vector3(-36, 0, 49), "type": "fight",
		"lines": [
			["Order", "Bring the sister alive. She washes linen at the west wall. Ask her where he put the book."],
			["Leon", "Irene. She'll have gone back for the sheets. She paid for them herself."],
		],
	},
	{
		"title": "The Washerwoman", "chapter": "Bread Money",
		"goal": "Kill the guard and free Irene by the west wall",
		"pos": Vector3(-60, 0, 16), "type": "rescue",
		"lines": [
			["Irene", "Did Petros get up to the roof?"],
			["Leon", "Yes."],
			["Irene", "You can say the rest."],
			["Leon", "He died up there. I sat with him a little."],
			["Irene", "Good. He had a horror of being found in his bed."],
			["Irene", "The Scales keep their orders by the wool stalls. Steal me the next one. Two houses left."],
		],
	},
	{
		"title": "Two Addresses", "chapter": "Bread Money",
		"goal": "Steal the next order unseen at the wool stalls",
		"pos": Vector3(-36, 0, -6), "type": "steal",
		"flag": "warning", "options": ["Warn the other houses", "Warn the whole ward"],
		"lines": [
			["Order", "Take both keepers before the ward hears. Collect the seller's fee at the hay carts."],
			["Leon", "Nikos drew these little plans. He even put in the pear tree we fell out of."],
			["Irene", "My girls can slip the keepers out quietly. Or bang pans and get the whole ward moving."],
			["Irene", "If the Scales hear us, they'll go straight for the keepers. Which is it?"],
		],
	},
	{
		"title": "Seller's Fee", "chapter": "The Red Scales",
		"goal": "Hide in the hay to overhear the buyers",
		"pos": Vector3(-12, 0, -39), "type": "hide",
		"lines": [
			["Factor", "He wouldn't take coin. Wants a look at the gate book in the east archive."],
			["Clerk", "For three houses? I'd have asked for a boat."],
			["Factor", "Take his pass up to the northeast tower. Mind the watch by the dyers."],
		],
	},
	{
		"title": "Indigo", "chapter": "The Red Scales",
		"goal": "Reach the dyers' rooftop unseen",
		"pos": Vector3(24, 5, -24), "type": "sneak",
		"lines": [
			["Leon", "Two taps against a roof tile. A pause. One more."],
			["Leon", "He used to do that when he came in late. So I'd know to lift the latch."],
		],
	},
	{
		"title": "The Little Sister", "chapter": "The Red Scales",
		"goal": "Climb the northeast tower and confront Nikos",
		"pos": Vector3(48, 12, -48), "type": "talk", "npc": "brother",
		"lines": [
			["Nikos", "Before you do it, tell me who gets through the sea gate tonight."],
			["Leon", "The sick first. Then the children. You took the same oath."],
			["Nikos", "I saw a list of seats on the boats. You and me and our little sister."],
			["Leon", "That's a good joke. Did Petros laugh?"],
			["Nikos", "They said they'd hold him until I could copy the book. Leon, where is he?"],
			["Leon", "On his roof. I had to close his eyes twice."],
			["Nikos", "Here. Take my pass. Their clerk has the archive key. He's just south of the tower."],
			["Leon", "Stay out of my sight until I've read that book."],
		],
	},
	{
		"title": "Down to Earth", "chapter": "The Red Scales",
		"goal": "Dive south from the tower into the street",
		"pos": Vector3(48, 0, -36), "type": "leap",
		"lines": [
			["Clerk", "That's the other one! Get the key to the captain on Palace Road!"],
			["Leon", "West, then. I know where that road narrows."],
		],
	},
	{
		"title": "Palace Road", "chapter": "The Red Scales",
		"goal": "Take down the captain carrying the key",
		"pos": Vector3(12, 0, -8), "type": "boss",
		"lines": [
			["Leon", "The key still has its little ivory tag. Petros carved those letters."],
			["Leon", "East archive. Street door southeast of the palace, on the lane that runs north to the tower."],
		],
	},
	{
		"title": "Three Fares", "chapter": "The Gate Book",
		"goal": "Use the east archive door; read the gate book",
		"pos": Vector3(92, 0, -5), "type": "inspect",
		"lines": [
			["Gate book", "House of Leon. Two brothers, one infirm girl. Three fares paid to Master Markos."],
			["Leon", "A different hand below. A price beside each of us."],
			["Gate book", "Girl's place resold to a silk merchant. Boys' places held against good service."],
			["Leon", "He copied the old bread rolls. How many other dead and invented children paid for this fleet?"],
			["Leon", "Back out the south door. Irene can tell me whose hand this is."],
		],
	},
	{
		"title": "An Honest Hand", "chapter": "The Gate Book",
		"goal": "Exit south; show Irene the book on the roof",
		"pos": Vector3(48, 6, 24), "type": "talk", "npc": "civilian",
		"lines": [
			["Irene", "My brother's. See the way the ink pools at the end of his name? His hand would stick there."],
			["Leon", "Petros sold those places?"],
			["Irene", "For years. Last week he found writing under the lime in the cistern. After that he couldn't sleep."],
			["Irene", "He made a rubbing. Markos took it off him. His courier waits in the olive market."],
			["Leon", "What did it say?"],
			["Irene", "Enough to make a man start giving money back."],
		],
	},
	{
		"title": "Lampblack", "chapter": "The Gate Book",
		"goal": "Steal the courier's rubbing unseen",
		"pos": Vector3(-5, 0, 36), "type": "steal",
		"lines": [
			["Petros", "Orsa. A city here before the Greeks. They cut the passage we call ours."],
			["Petros", "The Brotherhood still speaks the first half of their oath. Someone took a chisel to the rest."],
			["Leon", "A thumbprint in black on the corner. Markos has one thumb with a seam across it."],
		],
	},
	{
		"title": "Good Service", "chapter": "The Gate Book",
		"goal": "Bring the rubbing to Markos atop the palace",
		"pos": Vector3(0, 10, 0), "type": "talk", "npc": "mentor",
		"lines": [
			["Markos", "I knew about your sister the day you boys came to me. You gave her different names."],
			["Leon", "You sold her place."],
			["Markos", "I bought a hull with it. Who do you think pays the rowers? Or feeds the children in our houses?"],
			["Leon", "We swore to take the sick first."],
			["Markos", "And I meant it. Then I watched a boat go under at the quay. Forty people climbed in on top of twelve."],
			["Markos", "I'll have a list tonight. Kill your brother and you'll still be on it."],
			["Leon", "I'd like to read the rest of my oath first. The cistern door is just west of here."],
		],
	},
	{
		"title": "Beneath the Lime", "chapter": "Orsa",
		"goal": "Use the door west of the palace; read the wall",
		"pos": Vector3(0, -10, -20), "type": "inspect",
		"lines": [
			["Leon", "The letters are gone. But the masons cut the same scene twice, once below the waterline."],
			["Leon", "A woman carrying a man. A child on her skirts. Our oath: the sick first, then the children."],
			["Leon", "Below them, a line of people passes a bowl along. The woman at the gate holds it out to empty air."],
			["Nikos", "Look at the back of the bowl. Here. By the steps."],
		],
	},
	{
		"title": "The Last Mouth", "chapter": "Orsa",
		"goal": "Speak to Nikos inside the cistern",
		"pos": Vector3(0, -10, 12), "type": "talk", "npc": "brother",
		"flag": "witness", "options": ["Tell Irene the truth", "Cover for Nikos"],
		"lines": [
			["Nikos", "Petros taught me these marks. A roof. A number. And here, always one stroke more."],
			["Leon", "How many in this house?"],
			["Nikos", "One more than you can count. A place for the stranger. That's the rest of it."],
			["Leon", "We could take people down to the beach that way. One extra to each family."],
			["Nikos", "If Irene will lend us her laundry crews. They'll have to keep the line in order."],
			["Nikos", "I can tell her what I did to Petros. But if she turns us away, you and I can't hold that crowd."],
		],
	},
	{
		"title": "The Bell Loft", "chapter": "Orsa",
		"goal": "Exit south; reach the high roof in the west",
		"pos": Vector3(-48, 9, 0), "type": "reach",
		"lines": [
			["Leon", "From up here the whole north lane looks red. The Scales have caught the man who rings the bell."],
			["Leon", "Without him the crews won't know when to come."],
		],
	},
	{
		"title": "A Tongue of Brass", "chapter": "Orsa",
		"goal": "Kill the guard and free the bell ringer",
		"pos": Vector3(-36, 0, -49), "type": "rescue",
		"lines": [
			["Ringer", "They wanted the fire peal. Empty the streets west of the palace so they could take the gate."],
			["Leon", "Ring for the washing instead."],
			["Ringer", "At this hour?"],
			["Leon", "Tell them it's a very big wash."],
		],
	},
	{
		"title": "Wash Day", "chapter": "Orsa",
		"goal": "Meet Irene on the northern rooftops",
		"pos": Vector3(0, 7, -48), "type": "talk", "npc": "civilian",
		"lines": [
			["Irene", "I'll stretch the lines from the cistern to the quay. Even in the dark they can follow a wet rope."],
			["Leon", "The Scales will cut it."],
			["Irene", "Then go and deal with their factor. He's taking tolls by the east wall already."],
		],
	},
	{
		"title": "Last Collection", "chapter": "The Sea Gate",
		"goal": "Kill the Red Scales factor in the east lane",
		"pos": Vector3(60, 0, 1), "type": "fight",
		"lines": [
			["Leon", "A pouch full of wedding rings. One of them still greasy with soap."],
			["Leon", "There's a second set of orders under his shirt."],
			["Order", "Let the first boat go. Follow Markos across the south roofs. Take the gate bar when he's alone."],
		],
	},
	{
		"title": "In His Footsteps", "chapter": "The Sea Gate",
		"goal": "Reach the south roof unseen to track Markos",
		"pos": Vector3(24, 6, 48), "type": "sneak",
		"lines": [
			["Leon", "There. Across the lane. He's carrying the bar himself."],
			["Leon", "He used to let us hang from it, one on either end. He'd lift us both clean off the ground."],
			["Markos", "I can hear you breathing, boy. Come down."],
		],
	},
	{
		"title": "One on Either End", "chapter": "The Sea Gate",
		"goal": "Defeat Master Markos in the south lane",
		"pos": Vector3(-12, 0, 48), "type": "boss",
		"lines": [
			["Markos", "Hold my head a little higher. That's it."],
			["Leon", "Why send me after him? You could have struck us both off the list."],
			["Markos", "I wanted one of you to come home."],
			["Leon", "I held him like that until my arm went to sleep."],
		],
	},
	{
		"title": "The Reckoning", "chapter": "The Sea Gate",
		"goal": "Find Nikos outside the cistern",
		"pos": Vector3(-12, 0, 7), "type": "talk", "npc": "brother",
		"lines": [
			["Nikos", "The walls have gone by the valley. You can hear the bells stopping, one after another."],
			["Leon", "How many can we take?"],
			["Nikos", "The names in the book will fit. To take a stranger with each house we'll need a second crossing."],
			["Leon", "Will the boats come back?"],
			["Nikos", "Would you?"],
			["Leon", "Give me the book. I'll call them through myself."],
		],
	},
	{
		"title": "How Many?", "chapter": "The Sea Gate",
		"goal": "Enter the cistern; lift the bar at the far end",
		"pos": Vector3(0, -10, -22), "type": "inspect",
		"flag": "gate", "options": ["Take the listed names", "One more per house"],
		"lines": [
			["Irene", "First family. A sailmaker and his two boys. There's an old woman hanging on to the younger one."],
			["Sailmaker", "She used to live above us. I don't know her name."],
			["Leon", "The boy has worked his hand into hers. He's watching my mouth."],
			["Irene", "How many in this house, Leon?"],
		],
	},
]

var secrets: Array = [
	{"pos": Vector3(-24, 8, 48), "title": "Bread Stamp",
		"text": "Three small suns pressed into clay. Nikos chipped a ray off mine so I'd know which loaf to lick."},
	{"pos": Vector3(-48, 8, -24), "title": "A Potter's Apology",
		"text": "An Orsan bowl, mended in lead. Under the foot: 'My daughter dropped it. I was the one who shouted.'"},
	{"pos": Vector3(-24, 8, -48), "title": "The Second Stair",
		"text": "An Orsan stair carved in a tile. A second flight runs under it, like the reflection of a bridge."},
	{"pos": Vector3(36, 0, -57), "title": "A Boy's Height",
		"text": "Marks on the stone for each spring of my life. After I passed him, Markos started measuring me barefoot."},
	{"pos": Vector3(48, 8, -24), "title": "Salt Flowers",
		"text": "White salt in the joints of an Orsan landing. At low tide there's a draught here, smelling of kelp."},
	{"pos": Vector3(98, 0, 2), "title": "A Loose Leaf",
		"text": "Petros drew the old shore twice. On the lower map, a second landing opens onto a long shelf of rock."},
	{"pos": Vector3(48, 5, 48), "title": "Two Names",
		"text": "Nikos scratched Anna into the tile. I wrote Zoe. We could never settle on a name for our sister."},
	{"pos": Vector3(11, -10, -10), "title": "The Ebb Mark",
		"text": "Under the silt, two flights of steps in relief. One is full of little fish. The other is full of feet."},
]


func dialogue(i: int, flags: Dictionary) -> Array:
	var lines: Array = steps[i].lines.duplicate(true)
	var quiet: bool = flags.get("warning", 0) == 0
	var told: bool = flags.get("witness", 0) == 0
	match steps[i].title:
		"Seller's Fee":
			if quiet:
				lines.push_front(["Clerk", "Both keepers gone. Beds still warm. Somebody slipped them word."])
			else:
				lines.push_front(["Clerk", "We have both keepers, but the whole ward's out. Hear those pans?"])
		"An Honest Hand":
			if quiet:
				lines.push_front(["Irene", "The other keepers are safe. I wish we'd had time to wake the people in their care."])
			else:
				lines.push_front(["Irene", "The ward got out. Both keepers were taken. Their wives came to me for news."])
		"Wash Day":
			if told:
				lines = [
					["Nikos", "I gave them your house. I drew them a plan of it."],
					["Irene", "Was the pear tree on it?"],
					["Nikos", "Yes."],
					["Irene", "Petros grew that from a pip. Stand over there. I can't work if I can see you."],
				] + lines
			else:
				lines = [
					["Irene", "Who told them where we lived?"],
					["Leon", "They had the bread rolls. Every address in the ward."],
					["Irene", "Then put your brother at the front of the line. Petros trusted him."],
				] + lines
		"The Reckoning":
			if told:
				lines.push_front(["Nikos", "Irene says I can go through when the last of her girls is safe. Fair enough."])
			else:
				lines.push_front(["Nikos", "She gave me Petros's place on the first boat. I couldn't get the words out."])
			if quiet:
				lines.push_front(["Leon", "The two keepers are here. They've got the sick on doors laid across their shoulders."])
			else:
				lines.push_front(["Leon", "Half the ward is waiting here with pots and pans still in their hands."])
	return lines


@warning_ignore("shadowed_variable")
func ending(flags: Dictionary, secrets: int) -> Dictionary:
	var quiet: bool = flags.get("warning", 0) == 0
	var told: bool = flags.get("witness", 0) == 0
	var title: String
	var lines: Array
	if flags.get("gate", 0) == 0:
		title = "Three Fares"
		lines = [
			["Leon", "Three. I had to say it again before the boy would let her go."],
			["Leon", "Every boat made the crossing. The silk merchant sat beside me with his feet on my bundle."],
			["Leon", "On the far shore the boy came up to me. He'd remembered her name."],
		]
	elif secrets >= 5:
		title = "The Lower Landing"
		lines = [
			["Leon", "Four. And when the first boats filled, I remembered the double stairs in the old city marks."],
			["Leon", "The tide had gone out. We took the rest down the lower stair and along the rocks beyond the wall."],
			["Irene", "That old woman went the whole way barefoot. Carried the boy's shoes so he could feel where it was slick."],
		]
	elif quiet:
		title = "The Return Tide"
		lines = [
			["Leon", "Four. We filled the boats before we reached the middle of the book."],
			["Leon", "The keepers we saved rowed back for us. They came so close to shore I could hear their knees crack."],
			["Irene", "We went back once more for the sleeping ward. By then the lane was empty."],
		]
	else:
		title = "The Long Rope"
		lines = [
			["Leon", "Four. The ward passed the children overhead until the boats were full. None came back."],
			["Irene", "We pulled the washing lines in after us. Three days we lived in the belly of that city."],
			["Leon", "On the fourth we came up into a street we knew. Someone had hung our pots back on the doors."],
		]
	if told:
		lines.append(["Leon", "Nikos stayed with the laundry crews. Irene says he kept his word. That's all she'll say."])
	else:
		lines.append(["Leon", "Nikos sailed in Petros's place. Each year Irene sends him pears. Each year I tell him to tell her."])
	if secrets == self.secrets.size():
		lines.append(["Leon", "In the margin of the gate book, under our sister's name, I wrote the other one. Anna Zoe. Both."])
	return {"title": title, "lines": lines}
