include('Treasurehider-Doom.lua')   -- Doom: auto-lock Nicander's Necklace + Gishdubar Sash until it's gone
include('Treasurehider-WarpGear.lua')   -- Warp Ring, Maat's Cap etc.: stay on when equipped by hand
--TP set toggle input: //gs c toggle TP set----1 Standard, 2 Solo, 3 Marches, 4 AccuracyLite, 5 AccuracyMax, 6 DT, 7 DTAccuracy--
--Idle set toggle input: //gs c toggle Idle set----1 Standard, 2 DT--
enmity_spells = S {"Provoke", "Animated Flourish"}
function get_sets()
	send_command("bind f10 gs c toggle Idle set")
	send_command("bind f9 gs c equip TP set")
	send_command("bind f11 gs c equip DT set")
	send_command("bind f12 gs c equip Hybrid set")
	send_command("bind !f9 gs c cycle WeaponSet")
	
	function file_unload()
		send_command("unbind ^f9")
		send_command("unbind ^f10")
		send_command("unbind ^f11")

		send_command("unbind !f9")
		send_command("unbind !f10")
		send_command("unbind !f11")

		send_command("unbind f9")
		send_command("unbind f10")
		send_command("unbind f11")
	end
	
	--Weapon Sets--
	
	sets.Weapons = {}
	sets.Weapons.index = {'Chango','NaeglingShield', 'LoxoticShield','Ukon'} -- Laphria, Shining One, Farsha, Ikenga's Axe not owned
	Weapons_ind = 1
	
	sets.Weapons.Chango = {main ="Chango",sub="Utu Grip"}
	
	sets.Weapons.Laphria = {main = "Laphria",sub="Utu Grip"}

	sets.Weapons.NaeglingShield = {main = "Naegling", sub ="Blurred Shield +1"}
	
	sets.Weapons.LoxoticShield ={main = "Loxotic Mace +1", sub ="Blurred Shield +1"}
	
	sets.Weapons.ShiningOne =  {main ="Shining One",sub="Utu Grip"}
	
	sets.Weapons.Ukon = {main ="Ukonvasara",sub="Utu Grip"}
	
	sets.Weapons.Farsha ={ main ="Farsha", sub = "Blurred Shield +1"}
	
	sets.Weapons.IkengaAxe ={ main ="Ikenga's Axe", sub = "Blurred Shield +1"}
	
	--sets.Weapons.Staff = {main ="Blurred Staff", sub="Utu Grip"}
	
	
	--Artifact / Relic / Empyrean--
	-- Picks the best version of each piece you are carrying (inventory or any wardrobe).
	-- GearSwap can't see storage slips: take the gear out of the slip first, then //gs reload.
	local res = require('resources') -- GearSwap has no global res unless the job file loads it
	local carried = {}
	local bags = windower.ffxi.get_items()
	for _,bag in ipairs({'inventory','wardrobe','wardrobe2','wardrobe3','wardrobe4','wardrobe5','wardrobe6','wardrobe7','wardrobe8'}) do
		if bags and bags[bag] then
			for _,item in ipairs(bags[bag]) do
				if item.id and item.id > 0 and res.items[item.id] then carried[res.items[item.id].en:lower()] = true end
			end
		end
	end
	jse_missing = {}
	function best(list)
		for _,name in ipairs(list) do
			if carried[name:lower()] then return name end
		end
		jse_missing[#jse_missing+1] = list[#list]
			return list[#list] -- not carried: falls back to the lowest version
	end
	AF = {
		Head  = best({"Pumm. Mask +4","Pummeler's Mask +3","Pummeler's Mask +2","Pumm. Mask +1","Pummeler's Mask"}),
		Body  = best({"Pumm. Lorica +4","Pumm. Lorica +3","Pumm. Lorica +2","Pumm. Lorica +1","Pummeler's Lorica"}),
		Hands = best({"Pumm. Mufflers +4","Pumm. Mufflers +3","Pumm. Mufflers +2","Pumm. Mufflers +1","Pumm. Mufflers"}),
		Legs  = best({"Pumm. Cuisses +4","Pumm. Cuisses +3","Pumm. Cuisses +2","Pumm. Cuisses +1","Pumm. Cuisses"}),
		Feet  = best({"Pumm. Calligae +4","Pumm. Calligae +3","Pumm. Calligae +2","Pumm. Calligae +1","Pumm. Calligae"}),
	}
	RELIC = {
		Head  = best({"Agoge Mask +4","Agoge Mask +3","Agoge Mask +2","Agoge Mask +1","Agoge Mask"}),
		Body  = best({"Agoge Lorica +4","Agoge Lorica +3","Agoge Lorica +2","Agoge Lorica +1","Agoge Lorica"}),
		Hands = best({"Agoge Mufflers +4","Agoge Mufflers +3","Agoge Mufflers +2","Agoge Mufflers +1","Agoge Mufflers"}),
		Legs  = best({"Agoge Cuisses +4","Agoge Cuisses +3","Agoge Cuisses +2","Agoge Cuisses +1","Agoge Cuisses"}),
		Feet  = best({"Agoge Calligae +4","Agoge Calligae +3","Agoge Calligae +2","Agoge Calligae +1","Agoge Calligae"}),
	}
	EMPY = {
		Head  = best({"Boii Mask +3","Boii Mask +2","Boii Mask +1","Boii Mask"}),
		Body  = best({"Boii Lorica +3","Boii Lorica +2","Boii Lorica +1","Boii Lorica"}),
		Hands = best({"Boii Mufflers +3","Boii Mufflers +2","Boii Mufflers +1","Boii Mufflers"}),
		Legs  = best({"Boii Cuisses +3","Boii Cuisses +2","Boii Cuisses +1","Boii Cuisses"}),
		Feet  = best({"Boii Calligae +3","Boii Calligae +2","Boii Calligae +1","Boii Calligae"}),
	}
	if #jse_missing > 0 then
		windower.add_to_chat(167, 'JSE not in inventory/wardrobes (on a slip?): '..table.concat(jse_missing, ', '))
	end

	--Idle Sets--
	sets.Idle = {}

	sets.Idle.index = {"Standard"} -- one idle set: Sakpata's x5 + Murky + Moonlight = DT-55 (DT idle mode removed)
	Idle_ind = 1
	Gear_Debug = 0
	Bravura = 0
	Chango = 0
	Sleeping_Mode = 0
	CurrentTP = 0
	TPBonus = 0

	DA_Back = {name="Cichol's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','"Dbl.Atk."+10','Phys. dmg. taken-10%',}} -- matches your owned DA cape
	WSD_Back = STR_Back -- no VIT cape owned
	Crit_Back = DA_Back -- no separate crit cape owned
	STR_Back = {name="Cichol's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}} -- matches your owned WSD cape (PDT-10, not DT-5)
	Acc_Head = "Flam. Zucchetto +2" -- was Acc_head, but sets use Acc_Head (head slot was empty)
	-- Valorous Mask (TH) not owned
	--TH_Head = {name="Valorous Mask", augments={'Blood Pact Dmg.+3','Potency of "Cure" effect received+7%','"Treasure Hunter"+2','Mag. Acc.+7 "Mag.Atk.Bns."+7',}}
	WSD_Head = RELIC.Head
	TP_Body ={ name="Valorous Mail", augments={'Accuracy+18','"Dbl.Atk."+5','DEX+5','Attack+15',}} -- matches your owned DA Valorous Mail
	WSD_Legs ="Nyame Flanchard"
	WSD_Hands = EMPY.Hands
	WSD_Body = "Nyame Mail"

	sets.Idle.Standard = {
		--ammo = "Staunch Tathlum +1",
		ammo ="Aurgelmir Orb +1",
		head="Sakpata's Helm", -- Null Masque not owned
		neck = "Warder's Charm +1",
		right_ear = "Eabani earring",
		left_ear = "Infused Earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring2 = "Murky Ring", -- Defending Ring is in the Mog Locker
		ring1 = {name="Moonlight Ring",bag="wardrobe3"}, -- Shneddick Ring not owned
		waist = "Null Belt",
		legs = "Sakpata's Cuisses",
		feet = "Sakpata's leggings",
		back="Null Shawl",
	}

	sets.Idle.DT = {
		ammo = "Staunch Tathlum +1",
		neck = "Loricate Torque +1",
		right_ear = "Eabani earring",
		left_ear = "Hearty Earring",
		head="Sakpata's Helm", -- Null Masque not owned
		body="Sakpata's Plate",
		hands="Sakpata's Gauntlets",
		legs="Sakpata's Cuisses",
		ring1 = "Moonlight Ring",
		ring2 = "Murky Ring", -- Defending Ring is in the Mog Locker
		back="Null Shawl",
		waist = "Null Belt",
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	--TP Sets--
	sets.TP = {}

	--1=Standard, 2=One Handed, 3=Chango Set, 4=AccuracyFull, 5=DT, 6=DT Aftermath, 7=H2H, 8=DW, 9=Hybrid, 10= HybridSB,11= UkonAM --
	sets.TP.index = {"Standard", "OH", "Chango", "AccuracyFull", "DT", "DTAM", "H2H","DW", "Hybrid", "HybridSB","UkonAM"}
	Melee_Default = 1
	TP_ind = 1
	
	sets.TP.Standard ={
		-- ammo ="Aurgelmir Orb +1",
		head="Hjarrandi Helm",
		ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		--head="Sakpata's Helm",
		body=EMPY.Body,
		hands="Sakpata's Gauntlets",
		legs=AF.Legs,
		feet=AF.Feet,
		neck="Combatant's Torque", -- War. Beads +2 not owned
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Schere Earring",
		right_ear="Boii Earring +2",
		left_ring="Niqmaddu Ring",
		right_ring="Moonlight Ring",
		back=DA_Back
	}

	sets.TP.OH = {
		ammo = "Coiste Bodhar",
		--head = "Hjarrandi Helm",
		head="Sakpata's Helm",
		neck = "Combatant's Torque", -- War. Beads +2 not owned
		left_ear = "Schere Earring",
		right_ear = "Telos earring",
		--body={ name="Valorous Mail", augments={'Accuracy+30','"Dbl.Atk."+4','DEX+7',}},
		body = TP_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = "Flamma ring",
		ring2 = "Chirich Ring +1",
		back = DA_Back,
		waist = "Ioskeha belt +1",
		--legs = "Pummeler's cuisses +3",
		legs="Sakpata's Cuisses",
		feet = AF.Feet
	}

	sets.TP.Chango ={
		-- ammo ="Aurgelmir Orb +1",
		head="Hjarrandi Helm",
		ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		--head="Sakpata's Helm",
		body=EMPY.Body,
		hands="Sakpata's Gauntlets",
		legs=AF.Legs,
		feet=AF.Feet,
		neck="Combatant's Torque", -- War. Beads +2 not owned
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Schere Earring",
		right_ear="Boii Earring +2",
		left_ring="Niqmaddu Ring",
		right_ring="Moonlight Ring",
		back=DA_Back
	}

	sets.TP.H2H = {
		ammo = "Yetshila +1",
		head = "Hjarrandi Helm",
		neck = "Combatant's Torque", -- War. Beads +2 not owned
		left_ear = "Brutal earring",
		right_ear = "Telos earring",
		body = TP_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = "Flamma ring",
		back = DA_Back,
		waist = "Ioskeha belt +1",
		--legs = "Pummeler's cuisses +3",
		legs="Sakpata's Cuisses",
		feet = AF.Feet
	}

	sets.TP.AccuracyFull = {
		ammo = "Coiste Bodhar",
		head = Acc_Head,
		neck = "Combatant's Torque", -- Subtlety Spectacles not owned
		left_ear = "Dignitary's earring",
		right_ear = "Telos earring",
		body = TP_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = {name="Moonlight Ring",bag="wardrobe3"},
		ring2 = "Chirich Ring +1",
		back = DA_Back,
		waist = "Sailfi Belt +1",
		--legs = "Pummeler's cuisses +3",
		legs="Sakpata's Cuisses",
		feet = AF.Feet
	}

	sets.TP.DT = {
		ammo="Staunch Tathlum +1",
		head="Sakpata's Helm",
		body="Sakpata's Plate",
		hands="Sakpata's Gauntlets",
		legs="Sakpata's Cuisses",
		feet="Sakpata's Leggings",
		neck="Combatant's Torque", -- War. Beads +2 not owned
		waist="Ioskeha Belt +1",
		left_ear="Telos Earring",
		right_ear="Hearty Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Chirich Ring +1",
		back= DA_Back
	}

	sets.TP.DTAM = {
		ammo = "Staunch Tathlum +1",
		head = "Hjarrandi Helm",
		neck="Combatant's Torque", -- War. Beads +2 not owned
		left_ear = "Schere Earring",
		right_ear = "Telos earring",
		body = TP_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = "Moonlight Ring",
		back = DA_Back,
		waist = "Ioskeha belt +1",
		legs="Sakpata's Cuisses",
		----legs = "Pummeler's cuisses +3",
		legs="Sakpata's Cuisses",
		feet = AF.Feet
	}

	sets.TP.DW = {

		ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head="Sakpata's Helm",
		body=TP_Body,
		hands={ name="Emi. Gauntlets +1", augments={'HP+65','DEX+12','Accuracy+20',}},
		legs=AF.Legs,
		feet=AF.Feet,
		neck="Combatant's Torque", -- War. Beads +2 not owned
		waist="Ioskeha Belt +1",
		left_ear="Eabani Earring", -- DW+4 (Suppanomimi not owned)
		right_ear="Schere Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Moonlight Ring",
		back= DA_Back
	}
	
	sets.TP.Hybrid = {
		--ammo = "Coiste Bodhar",
		ammo ="Aurgelmir Orb +1",
		head="Sakpata's Helm",
		body="Sakpata's Plate",
		hands="Sakpata's Gauntlets",
		legs="Sakpata's Cuisses",
		feet="Sakpata's Leggings",
		neck="Combatant's Torque", -- War. Beads +2 not owned
		--waist="Ioskeha Belt +1",
		waist = "Sailfi Belt +1",
		right_ear="Boii Earring +2",
		left_ear="Schere Earring",
		right_ring="Moonlight Ring",
		--right_ring="Chirich Ring +1",
		left_ring = "Niqmaddu Ring",
		back= DA_Back
	}
	
	sets.TP.HybridSB = {
		--ammo = "Coiste Bodhar",
		ammo ="Aurgelmir Orb +1",
		head="Sakpata's Helm",
		body="Sakpata's Plate",
		hands="Sakpata's Gauntlets",
		legs="Sakpata's Cuisses",
		feet="Sakpata's Leggings",
		neck="Combatant's Torque", -- War. Beads +2 not owned
		waist="Ioskeha Belt +1",
		left_ear="Telos Earring",
		right_ear="Schere Earring",
		--right_ring="Moonlight Ring",
		right_ring="Chirich Ring +1",
		left_ring = "Niqmaddu Ring",
		back= DA_Back
	}
	
	sets.TP.UkonAm ={
	    ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head="Sakpata's Helm",
		--body="Sakpata's Plate",
		body="Hjarrandi Breast.",
		hands="Sakpata's Gauntlets",
		legs=RELIC.Legs,
		feet="Sakpata's Leggings",
		neck="Combatant's Torque", -- War. Beads +2 not owned
		waist="Ioskeha Belt +1",
		--left_ear="Cessance Earring",
		left_ear="Brutal Earring",
		right_ear="Schere Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Moonlight Ring",
		back= DA_Back
	}
	
	sets.TP.Fencer = {
		ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head="Hjarrandi Helm",
		body="Sakpata's Plate",
		hands="Sakpata's Gauntlets",
		legs=AF.Legs,
		feet=AF.Feet,
		neck="Combatant's Torque", -- Vim Torque +1 not owned
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Cessance Earring",
		right_ear="Schere Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Moonlight Ring",
		back= DA_Back
	}

	--Weaponskill Sets--
	sets.WS = {}

	sets.UpheavalWSD = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = WSD_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,		
		legs = EMPY.Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.UpheavalDA = {
		ammo = "Knobkierrie",
		head = "Sakpata's Helm",
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Schere Earring",
		right_ear = "Moonshade earring",
		body = WSD_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring", -- Beithir Ring not owned
		back = WSD_Back,
		waist = "Fotia belt",
		--legs = WSD_Legs,		
		legs = EMPY.Legs,
		feet = AF.Feet
	}

	sets.UF = {
		ammo = "Yetshila +1",
		head = "Blistering Sallet +1",
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Schere Earring",
		right_ear = "Boii Earring +2",
		body = "Hjarrandi Breast.",
		hands = "Nyame Gauntlets",
		--hands = "Flamma Manopolas +2",
		ring1 = "Niqmaddu ring",
		ring2 = "Hetairoi ring",
		back = Crit_Back,
		waist = "Sailfi Belt +1",
		legs = EMPY.Legs,
		feet = EMPY.Feet	}

	sets.RR = {
		ammo = "Yetshila +1",
		head = "Blistering Sallet +1",
		neck = "Fotia gorget",
		left_ear = "Schere Earring",
		right_ear = "Boii Earring +2",
		body = "Hjarrandi Breast.",
		hands = "Flamma manopolas +2",
		ring1 = "Niqmaddu ring",
		ring2 = "Hetairoi ring",
		back = Crit_Back,
		waist = "Sailfi Belt +1",
		legs = EMPY.Legs,
		feet = EMPY.Feet	}

	sets.Steelcyclone = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.Break = {
		ammo="Pemphredo Tathlum",
		head="Sakpata's Helm", -- Null Masque not owned
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Moonlight Necklace",
		waist="Null Belt",
		right_ear="Boii Earring +2",
		left_ear="Crep. Earring",
		right_ring="Stikini Ring +1",
		left_ring={ name="Metamor. Ring +1", augments={'Path: A',}},
		back="Null Shawl",
	}

	sets.KingsJusticeDA = {
		ammo = "Coiste Bodhar",
		head = "Flam. Zucchetto +2",
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		right_ear = "Boii Earring +2",
		right_ear = "Moonshade Earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Sailfi Belt +1",
		legs = "Sakpata's Cuisses",
		feet = "Flam. Gambieras +2"
	}

	sets.KingsJusticeWSD = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,		
		legs = EMPY.Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.FellCleave = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.MT = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia Gorget",
		left_ear = "Thrud Earring",
		right_ear = "Telos earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Fotia Belt",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.Savage = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,		
		legs = EMPY.Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.SavageCrit = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,		
		legs = EMPY.Legs,
		feet = EMPY.Feet	}

	sets.Sanguine = {
		ammo = "Knobkierrie",
		head = "Pixie hairpin +1",
		neck = "Sanctity Necklace",
		right_ear = "Friomisi earring",
		left_ear = "Crep. earring",
		body = "Nyame Mail",
		hands = "Nyame Gauntlets",
		ring1 = "Epaminondas's Ring",
		ring2 = "Archon ring",
		back = STR_Back,
		waist = "Eschan stone",
		legs = "Nyame Flanchard",
		feet = "Nyame Sollerets",
	}

	sets.Requiescat = {
		ammo = "Coiste Bodhar",
		head = WS_Head,
		neck = "Fotia Gorget",
		right_ear = "Schere Earring",
		right_ear = "Moonshade Earring",
		body = "Sakpata's Plate",
		hands = "Valorous mitts",
		ring1 = "Niqmaddu Ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Fotia belt",
		legs = "Sakpata's Cuisses",
		feet = "Flam. Gambieras +2"
	}

	sets.Vorpal = {
		ammo = "Yetshila +1",
		head = "Flam. Zucchetto +2",
		neck = "Fotia Gorget",
		left_ear = "Schere Earring",
		right_ear = "Boii Earring +2",
		body="Hjarrandi Breast.",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = Crit_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = EMPY.Feet	}

	sets.Rampage = {
		ammo = "Yetshila +1",
		head = "Flam. Zucchetto +2",
		neck = "Fotia Gorget",
		left_ear = "Schere Earring",
		right_ear = "Boii Earring +2",
		body = "Sakpata's Plate",
		hands = "Flam. Manopolas +2",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = Crit_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = EMPY.Feet	}

	sets.Ruinator = {
		ammo = "Coiste Bodhar",
		head = "Flam. Zucchetto +2",
		neck = "Fotia Gorget",
		left_ear = "Brutal earring",
		right_ear = "Moonshade Earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = "Flam. Gambieras +2"
	}

	sets.Cloud = {
		ammo = "Knobkierrie",
		head = "Nyame Helm",
		neck = "Sanctity Necklace",
		left_ear = "Friomisi earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands="Nyame Gauntlets",
		ring1 = "Acumen Ring", -- Beithir Ring not owned
		ring2 = "Epaminondas's Ring",
		back = STR_Back,
		waist="Orpheus's Sash",
		legs = "Nyame Flanchard",
		feet = "Nyame Sollerets"
	}

	sets.Mistral = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,
		legs = EMPY.Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		
	}

	sets.MistralCrit = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Epaminondas's Ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,
		legs = EMPY.Legs,
		feet = EMPY.Feet
	}

	sets.Decimation = {
		ammo = "Coiste Bodhar",
		head = "Flam. Zucchetto +2",
		neck = "Fotia gorget",
		left_ear = "Schere Earring",
		right_ear = "Moonshade Earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = EMPY.Feet
	}

	sets.Resolution = {
		ammo = "Coiste Bodhar",
		head = "Flam. Zucchetto +2",
		neck = "Fotia gorget",
		right_ear = "Moonshade Earring",
		left_ear = "Schere Earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = "Flam. Gambieras +2"
	}

	sets.Scourge = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Flamma ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = STR_Back,
		waist = "Fotia Belt",
		--legs = WSD_Legs,
		legs = EMPY.Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		
	}

	sets.Groundstrike = {
		ammo = "Knobkierrie",
		head = WS_Head,
		neck = "Fotia Gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Niqmaddu ring",
		ring2 = "Ephramad's Ring",
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet="Sakpata's Leggings",
	}

	sets.Evisceration = {
		ammo = "Yetshila +1",
		head = "Blistering Sallet +1",
		neck = "Fotia Gorget",
		left_ear = "Schere Earring",
		right_ear = "Moonshade earring",
		body="Hjarrandi Breast.",
		hands = "Flamma manopolas +2",
		ring1 = "Niqmaddu ring",
		ring2 = "Ephramad's Ring", -- Begrudging Ring not owned
		back = Crit_Back,
		waist = "Fotia belt",
		legs = "Sakpata's Cuisses",
		feet = AF.Feet
	}

	sets.Truestrike = {
		ammo = "Yetshila +1",
		head = "Flam. Zucchetto +2",
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet = EMPY.Feet	
	}

	sets.Judgment = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring2 = "Ephramad's Ring",
		ring1 = "Epaminondas's Ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		--legs = WSD_Legs,
		legs = EMPY.Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.BH = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = "Nyame Mail",
		hands = WSD_Hands,
		ring2 = "Ephramad's Ring",
		ring1 = "Niqmaddu ring",
		back = STR_Back,
		waist = "Sailfi Belt +1",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.Hexa = {
		ammo = "Yetshila +1",
		head = "Blistering Sallet +1",
		neck = "Fotia Gorget",
		right_ear = "Boii Earring +2",
		left_ear = "Moonshade Earring",
		body = "Sakpata's Plate",
		hands = "Flamma manopolas +2",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = Crit_Back,
		waist = "Fotia belt",
		legs="Sakpata's Cuisses",
		feet = AF.Feet
	}

	sets.Penta = {
		ammo = "Coiste Bodhar",
		head = "Flam. Zucchetto +2",
		neck = "Fotia gorget",
		right_ear = "Moonshade earring",
		left_ear = "Cessance earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Sailfi Belt +1",
		Legs = EMPY.Legs,
		feet = AF.Feet
	}

	sets.StarDiver = {
		ammo = "Coiste Bodhar",
		head = "Flam. Zucchetto +2",
		neck = "Fotia gorget",
		right_ear = "Boii Earring +2",
		left_ear = "Moonshade earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = DA_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = AF.Feet
	}

	sets.Sonic = {
		ammo = "Knobkierrie",
		head = "Flam. Zucchetto +2",
		neck = "Fotia gorget",
		right_ear = "Boii Earring +2",
		left_ear = "Moonshade earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = STR_Back,
		waist = "Fotia belt",
		Legs = EMPY.Legs,
		feet = AF.Feet
	}

	sets.Wheeling = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		right_ear = "Moonshade earring",
		left_ear = "Thrud Earring",
		body = WSD_Body,
		hands = "Sakpata's Gauntlets",
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.Retribution = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.FullSwing = {
		ammo = "Knobkierrie",
		head = WSD_Head,
		neck = "Fotia gorget",
		left_ear = "Thrud Earring",
		right_ear = "Moonshade Earring",
		body = WSD_Body,
		hands = WSD_Hands,
		ring1 = "Niqmaddu ring",
		ring2 = {name="Moonlight Ring",bag="wardrobe3"},
		back = STR_Back,
		waist = "Fotia belt",
		legs = WSD_Legs,
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
	}

	sets.ID = {
		ammo = "Yetshila +1",
		head={ name="Blistering Sallet +1", augments={'Path: A',}},
		body= "Hjarrandi Breast.",
		hands = "Flam. Manopolas +2",
		--legs = WSD_Legs,
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet=EMPY.Feet,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		waist = "Sailfi Belt +1",
		left_ear= "Schere Earring",
		right_ear = {name = "Moonshade Earring", augments = {"Accuracy+4", "TP Bonus +250"}},
		left_ring = "Niqmaddu Ring",
		right_ring="Epaminondas's Ring",
		back = DA_Back,
	}
	
	sets.IDHigh = {
		ammo = "Yetshila +1",
		head={ name="Blistering Sallet +1", augments={'Path: A',}},
		body= "Sakpata's Plate",
		hands = EMPY.Hands,
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet=EMPY.Feet,
		neck = "Rep. Plat. Medal", -- War. Beads +2 not owned
		waist = "Sailfi Belt +1",
		right_ear= "Boii Earring +2",
		left_ear = {name = "Moonshade Earring", augments = {"Accuracy+4", "TP Bonus +250"}},
		left_ring = "Niqmaddu Ring",
		right_ring="Ephramad's Ring",
		back = STR_Back
	}
	
	sets.ResoWSD = {
		ammo = "Knobkierrie",
		head = {name = RELIC.Head, augments = {'Enhances "Savagery" effect'}},
		body = AF.Body,
		hands = "Sakpata's Gauntlets",
		legs="Sakpata's Cuisses",
		feet = "Sulev. Leggings +2",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = {name = "Moonshade Earring", augments = {"Accuracy+4", "TP Bonus +250"}},
		left_ear = "Thrud Earring",
		left_ring = {name="Moonlight Ring",bag="wardrobe3"},
		right_ring = "Niqmaddu Ring",
		back = {name = "Cichol's Mantle",augments = {"VIT+20", "Accuracy+20 Attack+20", "VIT+10", "Weapon skill damage +10%"}}
	}
	
	sets.AE = {    
		ammo={ name="Seeth. Bomblet +1", augments={'Path: A',}},
		head={ name="Nyame Helm", augments={'Path: C',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		neck="Sanctity Necklace",
		waist="Orpheus's Sash",
		left_ear="Thrud Earring",
		right_ear={ name="Moonshade Earring", augments={'Attack+4','TP Bonus +250',}},
		left_ring="Epaminondas's Ring",
		right_ring="Ephramad's Ring",
		back=STR_Back,
		}
		
	sets.WSMS = {
		ammo="Yetshila +1",
		head=RELIC.Head,
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Rep. Plat. Medal", -- War. Beads +2 not owned
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Thrud Earring",
		right_ear={ name="Moonshade Earring", augments={'Attack+4','TP Bonus +250',}},
		left_ring="Epaminondas's Ring",
		right_ring="Ephramad's Ring",
		back=STR_Back,
	}

	--Job Ability Sets--

	sets.JA = {}

	sets.JA.Berserk = {back = "Cichol's Mantle", feet = RELIC.Feet, body = AF.Body}

	sets.JA.Aggressor = {body = RELIC.Body, head = AF.Head}

	sets.JA.Warcry = {head = RELIC.Head}

	sets.JA.MightyStrikes = {hands = RELIC.Hands} -- Agoge Mufflers: Mighty Strikes duration

	sets.JA.Ret = {feet = EMPY.Feet}

	sets.JA.BloodRage = {body = EMPY.Body}

	sets.JA.Tomahawk = {
		--ammo = "Throwing Tomahawk", -- none owned; buy some to use Tomahawk
		feet = RELIC.Feet,
		Hands = "Volte Bracers",
		waist = "Chaac Belt",
		Legs ="Volte Hose",
	}
	
	sets.JA.Jumps = {
		ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head = "Hjarrandi Helm",
		body= "Hjarrandi Breast.",
		hands="Sakpata's Gauntlets",
		legs="Sakpata's Cuisses", -- Tatena. Haidate +1 not owned
		feet="Flam. Gambieras +2",
		neck="Combatant's Torque", -- Vim Torque +1 not owned
		waist="Sailfi Belt +1",
		left_ear="Telos Earring",
		right_ear="Crep. Earring",
		left_ring="Flamma Ring",
		right_ring="Chirich Ring +1",
		back = DA_Back
	}

	sets.Utility = {}
	sets.Utility.Sleeping = {} -- Opo-opo Necklace not owned

	sets.Utility.Doomed = {}   -- Doom gear is equipped and locked by Treasurehider-Doom.lua
	
	sets.Utility.Phalanx ={
	    ammo="Staunch Tathlum +1",
		body={ name="Odyss. Chestplate", augments={'"Counter"+3','Pet: INT+7','Phalanx +3','Accuracy+9 Attack+9','Mag. Acc.+5 "Mag.Atk.Bns."+5',}},
		hands={ name="Souv. Handsch. +1", augments={'HP+105','Enmity+9','Potency of "Cure" effect received +15%',}},
		legs="Sakpata's Cuisses",
		feet={ name="Souveran Schuhs +1", augments={'HP+105','Enmity+9','Potency of "Cure" effect received +15%',}},
		neck="Incanter's Torque",
		waist="Olympus Sash",
		left_ear="Mimir Earring",
		left_ring="Stikini Ring +1",
		right_ring="Stikini Ring +1",
		}

	sets.enmity = {
		ammo = "Sapience Orb",
		left_ear = "Trux Earring",
		back = DA_Back, -- Weard Mantle is PLD-only
		ring2 = "Petrov Ring",
		neck="Moonlight Necklace",
		hands = "Souveran Handschuhs +1",
		feet = "Souveran Schuhs +1",
		body = AF.Body,
		ring1 = "Flamma Ring",
		legs = "Souveran Diechlings +1",
		head = "Souveran Schaller +1"
	}

	--Precast Sets--
	sets.precast = {}
	sets.fastcast = {
		ammo = "Staunch Tathlum +1",
		head = "Sakpata's Helm", -- FC+8
		neck = "Loricate torque +1",
		right_ear = "Etiolation Earring",
		left_ear = "Sanare Earring",
		body = "Odyssean chestplate",
		hands = "Leyline Gloves",
		ring1 = "Prolix Ring",
		ring2 = "Murky Ring", -- Defending Ring is in the Mog Locker
		waist = "Flume Belt +1",
		feet = "Odyssean greaves"
	}
	sets.midcast = {
		ammo = "Staunch Tathlum +1",
		head = "Sakpata's Helm",
		neck = "Loricate torque +1",
		right_ear = "Hearty earring",
		left_ear = "Sanare earring",
		body = "Sakpata's Plate",
		hands = "Sakpata's Gauntlets",
		ring1 = {name="Moonlight Ring",bag="wardrobe3"},
		ring2 = "Murky Ring", -- Defending Ring is in the Mog Locker
		waist = "Ioskeha belt +1",
		legs = "Sulevia's cuisses +2",
		feet = "Amm greaves"
	}

	sets.AF1 = {body = AF.Body, head = AF.Head}
	sets.AF2 = {
		main = "Ragnarok",
		sub = "Utu Grip",
		body = RELIC.Body,
		head = RELIC.Head,
		hands = RELIC.Hands,
		feet = RELIC.Feet
	}
	sets.AF3 = {main = "Chango", body = EMPY.Body}
end

function precast(spell)
	if spell.action_type == "Magic" then
		equip(sets.fastcast)
		--send_command("@input /echo Fastcast Set")
	end
	if player.equipment.main == "Chango" or player.equipment.main == "Ikenga's Axe" then
		TPBonus = 500
	else
		TPBonus = 0
	end
	if player.equipment.legs ==  EMPY.Legs then
		TPBonus = TPBonus + 100
	else
		TPBonus = TPBonus
	end
	if buffactive["Warcry"] then
		TPBonus = TPBonus + 700
	end

	--if player.equipment.left_ear == 'Moonshade Earring' or player.equipment.right_ear == 'Moonshade Earring' then
	--	TPBonus = TPBonus + 250
	--end

	if spell.type == "WeaponSkill" then
		---Great Axe Weapon Skills---
		if spell.english == "Upheaval" then
			if spell.target.distance <= 5.6 then
				TPBonus = TPBonus + 250
				CurrentTP = player.tp + TPBonus
				--send_command("@input /echo TP Bonus " .. TPBonus .. " CurrentTP " .. CurrentTP)
				if CurrentTP > 1500 then
					equip(sets.UpheavalWSD)
					
				-- if buffactive['Mighty Strikes'] then
					-- equip(sets.WSMS)
				-- end
				else
					equip(sets.UpheavalDA)
				end
			else
				cancel_spell()
				windower.add_to_chat(121, "Canceled " .. spell.name .. " " .. spell.target.name .. " is Too Far")
			end
		elseif spell.english == "Impulse Drive" then
			if spell.target.distance <= 5.6 then
				TPBonus = TPBonus + 250
				CurrentTP = player.tp + TPBonus
				send_command("@input /echo TP Bonus " .. TPBonus .. " CurrentTP " .. CurrentTP)
				if CurrentTP > 1500 then
					--equip(sets.UpheavalWSD)
					equip(sets.IDHigh)
					-- if buffactive['Mighty Strikes'] then
						-- equip(sets.WSMS)
					-- end
					--send_command("@input /echo ID Crit Damage WSD Set")
				else
					equip(sets.ID)
					--equip(sets.UpheavalWSD)
					--send_command("@input /echo ID Crit Rate DA Set")
				end
			else
			cancel_spell()
			windower.add_to_chat(121, "Canceled " .. spell.name .. " " .. spell.target.name .. " is Too Far")
			end
		elseif spell.english == "Ukko's Fury" then
			equip(sets.UF)
			--send_command("@input /echo UF Set")
		elseif spell.english == "Metatron Torment" then
			equip(sets.MT)
			--send_command("@input /echo MT Set")
		elseif spell.english == "Fell Cleave" then
			equip(sets.FellCleave)
			--send_command("@input /echo FC Set")
		elseif spell.english == "King's Justice" then
			--equip(sets.KingsJusticeDA)
			--send_command('@input /echo KJ Set')
			TPBonus = TPBonus + 250
			CurrentTP = player.tp + TPBonus
			--send_command("@input /echo TP Bonus " .. TPBonus .. " CurrentTP " .. CurrentTP)
			if CurrentTP > 1500 then
				equip(sets.KingsJusticeWSD)
				--send_command("@input /echo KJ WSD Set")
				if buffactive['Mighty Strikes'] then
					equip(sets.WSMS)
				end
			else
				equip(sets.KingsJusticeDA)
				--send_command("@input /echo KJ DA Set")
			end
		elseif spell.english == "Steel Cyclone" then
			equip(sets.Steelcyclone)
			--send_command("@input /echo Steel Cyclone Set")
		elseif spell.english == 'Raging Rush' then
			equip(sets.RR)
			send_command('@input /echo Raging Rush Set')
		elseif
			spell.english == "Full Break" or spell.name == "Armor Break" or spell.name == "Shield Break" or
			spell.name == "Weapon Break" or	spell.name == "Leg Sweep" or spell.name == "Flat Blade" then
			equip(sets.Break)
			--send_command("@input /echo Break Set")
		elseif spell.english == "Disaster" then
		CurrentTP = player.tp + TPBonus
		 if CurrentTP > 2700 then
			equip(set_combine(sets.KingsJusticeWSD, {right_ear = "Schere Earring"}))
		else		 
			equip(sets.KingsJusticeWSD)
		end	
	---Great Sword Weapon Skills---
		elseif spell.english == "Resolution" then
			if spell.target.distance <= 5.6 then	
				equip(sets.Resolution)
			--equip(sets.ResoWSD)
				--send_command("@input /echo Resolution Set")
			else
			cancel_spell()
			windower.add_to_chat(121, "Canceled " .. spell.name .. " " .. spell.target.name .. " is Too Far")
			end
		elseif spell.english == "Scourge" then
			equip(sets.Scourge)
			--send_command("@input /echo Scourge Set")
		elseif spell.english == "Ground Strike" then
			equip(sets.Groundstrike)
			--send_command("@input /echo Ground Strike Set")
		elseif spell.english == "Ruinator" then
			equip(sets.Ruinator)
			--send_command("@input /echo Ruinator Set")
		elseif spell.english == "Mistral Axe" or spell.english == "Calamity" then
			CurrentTP = player.tp + TPBonus
			if CurrentTP > 1390 then
				equip(set_combine(sets.Mistral, {right_ear = "Schere Earring"}))
			else
				equip(sets.Mistral)
			end
		elseif spell.english == "Cloudsplitter" or spell.english == "Red Lotus Blade" or spell.english == "Seraph Blade" or spell.english == "Earth Crusher"  then
			equip(sets.Cloud)
			--send_command("@input /echo Magic WS Set")
		elseif spell.english == "Cataclysm" then
			equip(sets.Cata)
		elseif spell.english == "Decimation" then
			equip(sets.Decimation)
			--send_command("@input /echo Decimation Set")
		elseif spell.english == "Rampage" then
			---Sword Weapon Skills---
			equip(sets.Rampage)
			--equip(sets.ResoWSD)
			--send_command("@input /echo Rampage Set")
		elseif spell.english == "Savage Blade" then
			if spell.target.distance <= 5.6 then
				CurrentTP = player.tp + TPBonus
				if CurrentTP > 1500 then
					equip(set_combine(sets.Savage, {right_ear = "Schere Earring"}))
				else
					equip(sets.Savage)
				end
			cancel_spell()
			windower.add_to_chat(121, "Canceled " .. spell.name .. " " .. spell.target.name .. " is Too Far")
			end
		elseif spell.english == "Requiescat" then
			equip(sets.Requiescat)
				--send_command("@input /echo Requiescat Set")
		elseif spell.english == "Sanguine Blade" then
			equip(sets.Sanguine)
			--send_command("@input /echo Sanguine Blade Set")
		elseif spell.english == "Vorpal Blade" then
			---Club Weapon Skills---
			equip(sets.Vorpal)
			--send_command("@input /echo Vorpal Blade Set")
		elseif spell.english == "Black Halo" then
			equip(sets.BH)
			--send_command("@input /echo BH Set")
		elseif spell.english == "Judgment" then
			if spell.target.distance <= 5.6 then
				CurrentTP = player.tp + TPBonus
				if CurrentTP > 1500 then
					equip(set_combine(sets.Judgment, {right_ear = "Schere Earring"}))
				else
					equip(sets.Judgment)
				end
			else
			cancel_spell()
			windower.add_to_chat(121, "Canceled " .. spell.name .. " " .. spell.target.name .. " is Too Far")
			end
		elseif spell.english == "True Strike" then
			equip(sets.Truestrike)
			--send_command("@input /echo TS Set")
		elseif spell.english == "Hexa Strike" then
			---Pole Arm Weapon Skills---
			equip(sets.Hexa)
			--send_command("@input /echo Hexa Set")
		elseif spell.english == "Penta Thrust" then
			--equip(sets.Penta)
			equip(sets.ResoWSD)
			--send_command("@input /echo Penta Set")
		elseif spell.english == "Stardiver" then
			--equip(sets.StarDiver)
			equip(sets.ResoWSD)
			--send_command("@input /echo StarDiver Set")
		elseif spell.english == "Sonic Thrust" then
			equip(sets.Sonic)
			--send_command("@input /echo Sonic Thrust Set")
		elseif spell.english == "Wheeling Thrust" then
			---Scythe Weapon Skills---
			equip(sets.Wheeling)
			--send_command("@input /echo Wheeling Thrust Set")
			---Staff Weapon Skills---
			equip(sets.Evisceration)
			--send_command("@input /echo Evisceration Set")
		elseif spell.english == "Retribution" then
			equip(sets.Retribution)
			--send_command("@input /echo Retribution Set")
		elseif spell.english == "Full Swing" then
			---H2H Weapon Skills---
			equip(sets.FullSwing)
			--send_command("@input /echo Full Swing Set")
		elseif spell.english == "Aeolian Edge" then
			equip(sets.AE)
		end
		else 
			equip(sets.Savage)
	end
	--JA Sets--
	if spell.type == "JobAbility" then
		if 	spell.english == "Provoke" or spell.english == "Animated Flourish" or spell.english == "Flash" or spell.english == "stun" then
			equip(sets.enmity)
			--send_command("@input /echo Enmity Set")
		elseif spell.english == "Berserk" then
			equip(set_combine(sets.enmity, sets.JA.Berserk))
		elseif spell.english == "Aggressor" then
			equip(set_combine(sets.enmity, sets.JA.Aggressor))
		elseif spell.english == "Warcry" then
			equip(set_combine(sets.enmity, sets.JA.Warcry))
		elseif spell.english == "Tomahawk" then
			equip(set_combine(sets.enmity, sets.JA.Tomahawk))
		elseif spell.english == "Blood Rage" then
			equip(set_combine(sets.enmity, sets.JA.BloodRage))
		elseif spell.english == "Mighty Strikes" then
			equip(set_combine(sets.enmity, sets.JA.MightyStrikes))
		elseif spell.english == "Jump" or spell.english == "High Jump" or spell.english == "Super Jump" then
			equip(sets.JA.Jumps)
		end
	end
end

function midcast(spell, act)
	if spell.action_type == "Magic" then
		if spell.name == "Utsusemi: Ichi" or spell.name == "Utsusemi: Ni" then
			equip(sets.midcast)
			--send_command("@input /echo Midcast DT Set")
		else
		end
	else
	end
end
function aftercast(spell)
	if player.status == "Engaged" then
		-- if player.equipment.main == "Bravura" and buffactive["Aftermath"] then
			-- TP_ind = 7
			-- equip(sets.TP[sets.TP.index[TP_ind]])
			-- send_command("@input /echo Bravura DT Set")
			-- if buffactive["doom"] or buffactive["curse"] then
				-- equip(sets.Utility.Doomed)
			-- end
			-- if buffactive["terror"] or buffactive["stun"] or buffactive["sleep"] then
				-- equip(sets.TP.DT)
			-- end
		-- elseif buffactive['Aftermath: Lv.3'] and player.equipment.main == "Ukonvasara" then
		if buffactive['Aftermath: Lv.3'] and player.equipment.main == "Ukonvasara" then
			--TP_ind = 12
			equip(sets.TP.UkonAm)
			send_command("@input /echo Ukon AM Set")
			if buffactive["doom"] or buffactive["curse"] then
				equip(sets.Utility.Doomed)
			end
			if buffactive["terror"] or buffactive["stun"] or buffactive["sleep"] then
				equip(sets.TP.DT)
			end
		else
			equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],sets.TP[sets.TP.index[TP_ind]]))
			--send_command("@input /echo TP Set")
			if buffactive["doom"] or buffactive["curse"] then
				equip(sets.Utility.Doomed)
			end
			if buffactive["terror"] or buffactive["stun"] or buffactive["sleep"] then
				equip(sets.TP.DT)
			end
		end

	else
		if Gear_Debug == 0 then
			equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],equip(sets.Idle.Standard)))
			if Sleeping_Mode == 1 then
				--equip({neck = "Opo-opo Necklace"}) -- not owned
			else
				equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],equip(sets.Idle.Standard)))
				--send_command("@input /echo Idle Set")
			end
		else
		end
	end
	if spell.interrupted == true then
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo WS failed using Set")
	end
end

function status_change(new, old)
	if new == "Engaged" then
		equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],sets.TP[sets.TP.index[TP_ind]]))
		if buff == "doom" or buff == "curse" then
			equip(sets.Utility.Doomed)
		end
		if buffactive['Aftermath: Lv.3'] and player.equipment.main == "Ukonvasara" then
			--TP_ind = 12
			equip(sets.TP.UkonAm)
			--send_command("@input /echo Ukon AM Set")
		end						
	else
		equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],equip(sets.Idle.Standard)))
		if buff == "doom" or buff == "curse" then
			equip(sets.Utility.Doomed)
		end
	end
end

function self_command(command)
	if command == "equip TP set" then
		if 	player.equipment.main == "Chango" or player.equipment.main == "Montante +1" or
				player.equipment.main == "Raetic Algol +1" or player.equipment.main == "Ukonvasara"
		 then
			TP_ind = 3
			equip(sets.TP[sets.TP.index[TP_ind]])
			send_command("@input /echo Chango Set")
		elseif player.equipment.main == "Exalted Spear" or player.equipment.main == "Exalted Spear +1" then
			TP_ind = 3
			equip(sets.TP[sets.TP.index[TP_ind]])
			send_command("@input /echo Spear Set")
		else
			TP_ind = 1
			equip(sets.TP[sets.TP.index[TP_ind]])
			send_command("@input /echo TP Set")
		end
	elseif command == "equip Idle set" then
		equip(sets.Idle.Standard)
		--send_command("@input /echo Idle Set")
	elseif command == "equip OH set" then
		TP_ind = 2
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo OH Set")
	elseif command == "equip OHAcc set" then
		TP_ind = 3
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo OHAcc Set")
	elseif command == "equip H2H set" then
		TP_ind = 7
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo H2H Set")
	elseif command == "equip DW set" then
		TP_ind = 8
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo DW Set")
	elseif command == "equip DT set" then
		if player.equipment.main == "Bravura" and buffactive["Aftermath"] then
			TP_ind = 6
			equip(sets.TP[sets.TP.index[TP_ind]])
			--send_command("@input /echo Bravura DT Set")
		else
			TP_ind = 5
			equip(sets.TP[sets.TP.index[TP_ind]])
			--send_command("@input /echo DT Set")
		end
	elseif command == "equip DTAM set" then
		TP_ind = 6
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo DTAM Set")
	elseif command == "equip Acc_Full set" then
		TP_ind = 4
		equip(sets.TP[sets.TP.index[TP_ind]])
		--send_command("@input /echo Acc_Full Set")
	elseif command == "equip Hybrid set" then
		TP_ind = 9
		equip(sets.TP.Hybrid)
		send_command("@input /echo Hybrid Set")
	elseif command == "equip HybridSB set" then
		TP_ind = 10
		equip(sets.TP.HybridSB)
		send_command("@input /echo Hybrid SB Set")
	elseif command == "change debug mode" then
		if Gear_Debug == 1 then
			Gear_Debug = 0
			--send_command("@input /echo Debug Mode Set to 0")
		else
			Gear_Debug = 1
			--send_command("@input /echo Debug Mode Set to 1")
		end
	elseif command == "set weapon set" then
		if player.equipment.main =="Chango" then
			Weapons_ind = 1
		elseif player.equipment.main == "Naegling" then
			Weapons_ind = 3
		elseif player.equipment.main == "Loxotic Mace +1" then
			Weapons_ind = 4
		elseif player.equipment.main == "Shining One" then
			Weapons_ind = 5
			--send_command("@input /echo Weapon set to 4")
		elseif player.equipment.main == "Ukonvasara" then
			Weapons_ind = 6
		elseif player.equipment.main == "Ikenga's Axe" then
			Weapons_ind = 8
		end
	elseif command == "cycle WeaponSet" then
		Weapons_ind = Weapons_ind + 1
		if Weapons_ind > #sets.Weapons.index then
			Weapons_ind = 1
		end
		send_command("@input /echo <----- Weapon Set changed to " .. sets.Weapons.index[Weapons_ind] .. " ----->")
		equip(sets.Weapons[sets.Weapons.index[Weapons_ind]])
	end
end

function buff_change(buff, gain)
	if (buff == "terror" or buff == "stun" or (buff == "sleep" or buff == "lullaby")) then
		if gain then
			if player.status == "Engaged" then
				equip(sets.TP.DT)
			elseif player.status == "Idle" then
				equip(sets.TP.DT)
			end
		else
			if player.status == "Engaged" then
				equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],sets.TP[sets.TP.index[TP_ind]]))
				if buffactive['Aftermath: Lv.3'] and player.equipment.main == "Ukonvasara"  then
					--TP_ind = 12
					equip(sets.TP.UkonAm)
					--send_command("@input /echo Ukon AM Set")
				end				
			elseif player.status == "Idle" then
				equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],equip(sets.Idle.Standard)))
			end
		end
	end
	if buff == "doom" or buff == "curse" then
		if gain then
			equip(sets.Utility.Doomed)
		else
			if player.status == "Engaged" then
				equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],sets.TP[sets.TP.index[TP_ind]]))
			elseif player.status == "Idle" then
				equip(set_combine(sets.Weapons[sets.Weapons.index[Weapons_ind]],equip(sets.Idle.Standard)))
			end
		end
	end
end

windower.register_event(
	"zone change",
	function()
		equip(sets.Idle.Standard)
	end
)
