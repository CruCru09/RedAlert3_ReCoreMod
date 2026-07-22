# Introduction

This is a MOD source code repository for Command & Conquer: Red Alert 3, developed on top of the Insurrection source code.

## Features

This is a MOD that follows the structure and conventions of the original source code, organized according to the Insurrection source code structure, with clear XML classification and well-commented files.

If you're a beginner, you can get started quickly with this package. The content is not overly extensive, and the structure is clear. We highly recommend beginners use these files for a quick start—it's much simpler than you might think! You can even package it directly without any modifications and use it as game files without issues.

### Why Choose Us?

First of all, our content is not overly extensive and has a clear structure, making it very suitable for beginners to get started with. Secondly, we have fixed some serious bugs from the original game, such as the freezing overload firing bug, the wall formation bug, and the destroyer's nano-shield invincibility bug. These three bugs are extremely severe in the original version, and we have resolved them using clever methods—some of which are quite straightforward. For example, the freezing overload firing bug was fixed by simply making frozen units or structures die immediately when affected by chrono or time-space effects, which easily solved the problem.

At the same time, our visual effects are not inferior either—though they may not be flashy, they are definitely sufficient! The visual quality is quite good. There are many clever combination effects that you can learn from and organize on your own.

Also, our initial priority plan was to complete the refactoring and optimization of the original game. Although some units haven't reached the state we ideally want yet, I think we have everything that's necessary. I believe you'll be glad that we kept the original MAX files—these can be opened directly with Max 9 and used right away. You don't have to guess or start from scratch for many things; you can just use our framework directly. Except for some files that might involve copyright issues, we have done our best to retain some original development files (though some of them may still have issues, and we might need to review them again later to remove unnecessary or problematic ones).

Here is a piece of code [for your convenience to check some important features you might want].

### Set up recoil effects on shell impact.
``` XML
			<!-- This is the projectile XML used for setting up the recoil effect.
			These two code snippets here make use of the original Spider's AttachUpdate system that handles burrowing into units. -->

			<!-- 
			  The principle is actually quite simple
			  it's about attaching the projectile to the unit that gets hit.
			  As for how exactly it's attached, the key lies in the weapon itself. You'll find what you're looking for in this directory: ReCore\Data\GlobalData.
			-->

			<FireWeaponUpdate
				id="ModuleTag_FireWeaponUpdate">
				<FireWeaponNugget
					WeaponName="RecoilAttachWeapon"
					FireDelay="0.0s">
				</FireWeaponNugget>
			</FireWeaponUpdate>
			
			<AttachUpdate
				id="ModuleTag_AttachUpdate"
				Range="1"
				Flags="STICK_TO_PARENT ADD_BOUNCE_TO_PARENT"
				BounceTimeout="0.5s"
				BounceAmount="0.2">
				<ObjectFilter
					Rule="ANY"
					Include="VEHICLE"
					Exclude="AIRCRAFT STRUCTURE"
					Relationship="ENEMIES NEUTRAL"/>
			</AttachUpdate>
```

`ReCore\Data\GlobalData\Weapon.xml`  These are some of the key configuration files. `AttackRange="10.0"`, `ChaseWeapon="true"`, `Radius="10"` — these all indicate that this is a melee weapon that requires a very close distance to perform an attack. However, this weapon only uses the attach module and does not have a damage module. So, we are essentially borrowing the weapon system to achieve the attach behavior we want. The reason is that the attach module has a crucial state setting — `STICK_TO_PARENT ADD_BOUNCE_TO_PARENT` `BounceTimeout="0.5s" BounceAmount="0.2"` — which is exactly the setting we need. You can also adjust these two related parameters to achieve your desired effect.

What do you think? Pretty clever design, isn't it? Since the original version didn't have a direct bounce function, we simply leveraged another module to achieve it. This is an important mindset in code design. But honestly, it's not as hard as you might think — you're just using existing modules, adding, removing, or tweaking them to get the effect you want. All the code has examples to refer to, so it's actually quite simple!

### Set your own music in the map!

Let's be real — adding dynamic music in Red Alert 3 is a pain. It takes tons of XML tweaks and extra tools. But when you strip it down to the simplest idea, it's not that bad! Now check out one of our coolest features.

We all know that in the map editor (if you don't know what the world map editor is, please search for related tutorials before reading this), there is a sound effect setting. In essence, it is just a Game Object module. So in the game engine's view, it is also an object — it just doesn't have a model assigned or collision enabled. This is one of the clever designs of the game engine, and we are going to take advantage of these features to achieve what we want.

``` XML
	<GameObject
		id="Amb_MusicLoop01"
		Side="Neutral"
		EditorSorting="AUDIO"
		KindOf="=$AMBIENTSOUND_KINDOF"
		EditorName="Amb_MusicSkylineLoop">
		<ArmorSet
			Armor="NoArmor" />
		<Body>
			<ImmortalBody
				id="ModuleTag_DummyBody"
				MaxHealth="1.0" />
		</Body>
		<AudioArraySound>
			<AudioEntry Sound="Amb_MusicSkylineLoop" AudioType="soundAmbient" />
		</AudioArraySound>
	</GameObject>

	---

	<AudioEvent
	id="Amb_MusicSkylineLoop"
	inheritFrom="AudioEvent:BaseSoundEffect"
	Volume="=$AMBIENT_VOLUME + 100"
	PerFileVolumeShift="-2"
	MinRange="=$AMB_MIN_RANGE + 10000000"
	MaxRange="=$AMB_MAX_RANGE + 10000000"
	Limit="3"
	Priority="LOWEST"
	Type="WORLD SHROUDED EVERYONE"
	Control="LOOP FADE_ON_KILL FADE_ON_START"
	SubmixSlider="MUSIC">
	<PerFilePitchShift
		Low="0"
		High="0" />
	<Sound>Skyline</Sound>
	</AudioEvent>
```

We can see that GameObject actually uses a small module called `<AudioArraySound>` to play music (or more precisely, sound). In the AudioEvent module, you can see that we've set some key parameters: `MinRange="=$AMB_MIN_RANGE + 10000000" and MaxRange="=$AMB_MAX_RANGE + 10000000"` — the minimum and maximum distances are set to be extremely far. This way, in theory, the entire map can hear our sound effects. Then we set it to loop playback — perfect! `Control="LOOP FADE_ON_KILL FADE_ON_START"`

So someone might ask: that's still a long way from dynamic music. You can't just have the map loop the same track forever — you can't switch it, you can't stop it. Actually, this is quite simple too. If you're familiar with the world map editor, I think you'll know how to handle the scripting part. For example, you can set up a countdown timer, and when the countdown ends, spawn a sound object at a certain location... That solves it, doesn't it? Pretty simple, right? Actually, you can get even more creative with it. There are many conditions you can use — you can make a specific unit enter a certain area to trigger a particular track, or set up real-time conditions based on your needs to achieve dynamic music playback! I think this should be completely feasible! Although it might be a bit painful for map creators... but that doesn't really matter. As long as we get what we want, it's all worth it!

`ReCore\Data\Neutral\Props\AudioAmbients.xml` **add** `ReCore\Data\Sounds\SoundEffects.xml`

### Stay tuned for more to come!