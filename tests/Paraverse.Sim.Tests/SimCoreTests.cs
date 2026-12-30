using Paraverse.Sim.Combat;
using Paraverse.Sim.Models;
using Paraverse.Sim.World;
using Xunit;

namespace Paraverse.Sim.Tests;

public sealed class SimCoreTests
{
    private static string FindDataDirectory()
    {
        var dir = new DirectoryInfo(AppContext.BaseDirectory);
        while (dir is not null)
        {
            var candidate = Path.Combine(dir.FullName, "data");
            if (Directory.Exists(candidate) && File.Exists(Path.Combine(candidate, "ships.json")))
                return candidate;
            dir = dir.Parent;
        }
        throw new DirectoryNotFoundException("Could not locate Paraverse data/ directory from test base path.");
    }

    [Fact]
    public void GameDataLoader_LoadsAndValidatesAllProjectJsonTables()
    {
        var db = GameDataLoader.LoadFromDirectory(FindDataDirectory());

        Assert.True(db.Ships.Count >= 10, "Expected at least 10 ship archetypes.");
        Assert.True(db.Weapons.Count >= 9, "Expected at least 9 weapon definitions.");
        Assert.True(db.Technologies.Count >= 7, "Expected at least 7 technologies across 3 branches.");
        Assert.True(db.Buildings.Count >= 7, "Expected at least 7 building definitions.");
        Assert.Empty(db.Validate());
    }

    [Fact]
    public void SimulationClock_RespectsPauseAndTimeScales()
    {
        var clock = new SimulationClock();
        int stepCalls = 0;

        // 1x speed for 0.25s => 5 ticks at 0.05s each
        int ticks = clock.Advance(0.25, _ => stepCalls++);
        Assert.Equal(5, ticks);
        Assert.Equal(5, stepCalls);
        Assert.Equal(0.25, clock.ElapsedSimSeconds, 6);

        // Active Pause => 0 ticks
        clock.IsPaused = true;
        Assert.Equal(0, clock.Advance(0.25, _ => stepCalls++));
        Assert.Equal(5, stepCalls);

        // Unpause at 4x speed for 0.10s => 0.40s sim time => 8 ticks
        clock.IsPaused = false;
        clock.SetTimeScale(4.0);
        int fastTicks = clock.Advance(0.10, _ => stepCalls++);
        Assert.Equal(8, fastTicks);
        Assert.Equal(13, stepCalls);
    }

    [Fact]
    public void DamageFormula_KineticIsMitigatedByHeavyArmor_WithPenetrationFloor()
    {
        var db = GameDataLoader.LoadFromDirectory(FindDataDirectory());
        var autocannon = db.Weapons["wpn_light_autocannon"]; // 14 dmg kinetic
        var railgun = db.Weapons["wpn_heavy_railgun"];       // 185 dmg kinetic
        var aegisArmor = db.Ships["ship_cruiser_aegis"].Armor; // 65 armor

        var lightHit = DamageFormula.ComputeHitDamage(autocannon, aegisArmor, 0.22, currentShield: 0);
        var heavyHit = DamageFormula.ComputeHitDamage(railgun, aegisArmor, 0.22, currentShield: 0);

        Assert.Equal(14 * DamageFormula.KineticArmorFloorRatio, lightHit.HullDamage, 4);
        Assert.Equal(185 - 65, heavyHit.HullDamage, 4);
        Assert.True(heavyHit.HullDamage > lightHit.HullDamage * 50);
    }

    [Fact]
    public void DamageFormula_EnergyBypassesArmor_AndUsesEnergyResist()
    {
        var db = GameDataLoader.LoadFromDirectory(FindDataDirectory());
        var ionBeam = db.Weapons["wpn_heavy_ion_beam"]; // 260 energy dmg
        var bc = db.Ships["ship_bc_sovereign"];          // 145 armor, 0.30 energyResist

        var hit = DamageFormula.ComputeHitDamage(ionBeam, bc.Armor, bc.EnergyResist, currentShield: 0);
        Assert.Equal(260 * (1.0 - 0.30), hit.HullDamage, 4);
    }

    [Fact]
    public void TargetSelection_DirectTargetsFrontRow_IndirectBypassesToBackRowCarrier()
    {
        var db = GameDataLoader.LoadFromDirectory(FindDataDirectory());
        var railgun = db.Weapons["wpn_heavy_railgun"];     // Direct
        var torpedo = db.Weapons["wpn_plasma_torpedo"];    // Indirect, prefers Carrier

        var enemies = new List<CombatShipSnapshot>
        {
            new("frigate_1", ShipClass.Frigate, CombatRow.Front, 680, 140, 14, 0.10),
            new("carrier_1", ShipClass.Carrier, CombatRow.Back, 9200, 2400, 110, 0.35)
        };

        var directTarget = DamageFormula.SelectTarget(railgun, enemies);
        var indirectTarget = DamageFormula.SelectTarget(torpedo, enemies);

        Assert.NotNull(directTarget);
        Assert.Equal("frigate_1", directTarget!.InstanceId);

        Assert.NotNull(indirectTarget);
        Assert.Equal("carrier_1", indirectTarget!.InstanceId);
    }

    [Fact]
    public void WorldState_Step_AdvancesResourcesAndOrbitalPositions()
    {
        var db = GameDataLoader.LoadFromDirectory(FindDataDirectory());
        var world = new WorldState(db);

        double metalBefore = world.Resources.Metal;
        double planetAngleBefore = world.ActiveSystem.Planets[0].OrbitAngleRad;

        world.Step(2.0);

        Assert.True(world.Resources.Metal > metalBefore);
        Assert.NotEqual(planetAngleBefore, world.ActiveSystem.Planets[0].OrbitAngleRad);
    }
}
