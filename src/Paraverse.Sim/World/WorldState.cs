using Paraverse.Sim.Models;

namespace Paraverse.Sim.World;

public sealed class ResourcePool
{
    public double Metal { get; set; } = 1200.0;
    public double Crystal { get; set; } = 420.0;
    public double Deuterium { get; set; } = 180.0;
    public double TechData { get; set; } = 65.0;

    public double MetalRatePerSec { get; set; } = 18.0;
    public double CrystalRatePerSec { get; set; } = 6.5;
    public double DeuteriumRatePerSec { get; set; } = 3.0;
    public double TechDataRatePerSec { get; set; } = 2.0;

    public void Step(double dt)
    {
        Metal += MetalRatePerSec * dt;
        Crystal += CrystalRatePerSec * dt;
        Deuterium += DeuteriumRatePerSec * dt;
        TechData += TechDataRatePerSec * dt;
    }
}

public sealed class PlanetBody
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public string Kind { get; init; } = "terran"; // terran, desert, ice, gas_giant, volcanic
    public double OrbitRadius { get; init; }
    public double Radius { get; init; }
    public double OrbitAngleRad { get; set; }
    public double AngularSpeedRadPerSec { get; init; }
    public bool HasRing { get; init; }

    public double X => Math.Cos(OrbitAngleRad) * OrbitRadius;
    public double Z => Math.Sin(OrbitAngleRad) * OrbitRadius;
}

public sealed class FleetUnitEntry
{
    public string ShipId { get; init; } = "";
    public int Count { get; set; }
}

public sealed class FleetState
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public string Faction { get; init; } = "player";
    public double OrbitRadius { get; init; }
    public double OrbitAngleRad { get; set; }
    public double AngularSpeedRadPerSec { get; init; }
    public double OrbitY { get; init; }
    public List<FleetUnitEntry> Units { get; init; } = new();

    public double X => Math.Cos(OrbitAngleRad) * OrbitRadius;
    public double Z => Math.Sin(OrbitAngleRad) * OrbitRadius;
}

public sealed class StarSystemState
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public double StarRadius { get; init; } = 12.0;
    public double StationOrbitRadius { get; init; } = 36.0;
    public double StationOrbitAngleRad { get; set; } = 0.65;
    public double StationAngularSpeedRadPerSec { get; init; } = 0.018;
    public List<PlanetBody> Planets { get; init; } = new();
    public List<FleetState> Fleets { get; init; } = new();

    public double StationX => Math.Cos(StationOrbitAngleRad) * StationOrbitRadius;
    public double StationZ => Math.Sin(StationOrbitAngleRad) * StationOrbitRadius;
}

public sealed class WorldState
{
    public GameDatabase Database { get; }
    public ResourcePool Resources { get; } = new();
    public StarSystemState ActiveSystem { get; }

    public WorldState(GameDatabase database)
    {
        Database = database;
        ActiveSystem = CreateHomeSystem();
    }

    public void Step(double dt)
    {
        Resources.Step(dt);

        ActiveSystem.StationOrbitAngleRad = WrapAngle(
            ActiveSystem.StationOrbitAngleRad + ActiveSystem.StationAngularSpeedRadPerSec * dt);

        foreach (var planet in ActiveSystem.Planets)
        {
            planet.OrbitAngleRad = WrapAngle(planet.OrbitAngleRad + planet.AngularSpeedRadPerSec * dt);
        }

        foreach (var fleet in ActiveSystem.Fleets)
        {
            fleet.OrbitAngleRad = WrapAngle(fleet.OrbitAngleRad + fleet.AngularSpeedRadPerSec * dt);
        }
    }

    private static double WrapAngle(double angle)
    {
        const double tau = Math.PI * 2.0;
        angle %= tau;
        return angle < 0 ? angle + tau : angle;
    }

    private static StarSystemState CreateHomeSystem()
    {
        return new StarSystemState
        {
            Id = "sys_para_alpha",
            Name = "侧位阿尔法星系 (Para-Alpha)",
            StarRadius = 11.5,
            StationOrbitRadius = 38.0,
            StationOrbitAngleRad = 0.55,
            StationAngularSpeedRadPerSec = 0.014,
            Planets = new List<PlanetBody>
            {
                new()
                {
                    Id = "pl_ironforge",
                    Name = "铁砧矿星 I",
                    Kind = "volcanic",
                    OrbitRadius = 26.0,
                    Radius = 2.6,
                    OrbitAngleRad = 2.4,
                    AngularSpeedRadPerSec = 0.042,
                    HasRing = false
                },
                new()
                {
                    Id = "pl_paraterra",
                    Name = "侧界新家园 II",
                    Kind = "terran",
                    OrbitRadius = 54.0,
                    Radius = 4.2,
                    OrbitAngleRad = 0.9,
                    AngularSpeedRadPerSec = 0.022,
                    HasRing = false
                },
                new()
                {
                    Id = "pl_crystal_ring",
                    Name = "苍晶巨行星 III",
                    Kind = "gas_giant",
                    OrbitRadius = 86.0,
                    Radius = 6.8,
                    OrbitAngleRad = 4.1,
                    AngularSpeedRadPerSec = 0.012,
                    HasRing = true
                },
                new()
                {
                    Id = "pl_frost_outpost",
                    Name = "霜环前哨 IV",
                    Kind = "ice",
                    OrbitRadius = 116.0,
                    Radius = 3.4,
                    OrbitAngleRad = 5.4,
                    AngularSpeedRadPerSec = 0.008,
                    HasRing = false
                }
            },
            Fleets = new List<FleetState>
            {
                new()
                {
                    Id = "flt_vanguard_01",
                    Name = "第一先遣主力舰队 (TF-01)",
                    Faction = "player",
                    OrbitRadius = 46.0,
                    OrbitAngleRad = 0.35,
                    AngularSpeedRadPerSec = 0.032,
                    OrbitY = 2.5,
                    Units = new List<FleetUnitEntry>
                    {
                        new() { ShipId = "ship_bc_sovereign", Count = 1 },
                        new() { ShipId = "ship_cruiser_aegis", Count = 2 },
                        new() { ShipId = "ship_cruiser_solaris", Count = 1 },
                        new() { ShipId = "ship_destroyer_lancer", Count = 3 },
                        new() { ShipId = "ship_frigate_vanguard", Count = 4 },
                        new() { ShipId = "ship_carrier_ark", Count = 1 }
                    }
                },
                new()
                {
                    Id = "flt_miner_01",
                    Name = "开拓采矿工程编队 (ENG-01)",
                    Faction = "player",
                    OrbitRadius = 68.0,
                    OrbitAngleRad = 1.9,
                    AngularSpeedRadPerSec = 0.025,
                    OrbitY = -1.2,
                    Units = new List<FleetUnitEntry>
                    {
                        new() { ShipId = "ship_utility_miner", Count = 3 },
                        new() { ShipId = "ship_frigate_recon", Count = 2 }
                    }
                },
                new()
                {
                    Id = "flt_pirate_01",
                    Name = "裂隙海盗游击队 (敌对侦测)",
                    Faction = "pirate",
                    OrbitRadius = 104.0,
                    OrbitAngleRad = 3.6,
                    AngularSpeedRadPerSec = -0.026,
                    OrbitY = 1.8,
                    Units = new List<FleetUnitEntry>
                    {
                        new() { ShipId = "ship_pirate_gunship", Count = 2 },
                        new() { ShipId = "ship_pirate_raider", Count = 5 }
                    }
                }
            }
        };
    }
}
