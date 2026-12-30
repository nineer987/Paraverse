using System.Text.Json;
using System.Text.Json.Serialization;

namespace Paraverse.Sim.Models;

public enum ShipClass
{
    Utility,
    Fighter,
    Corvette,
    Frigate,
    Destroyer,
    Cruiser,
    Battlecruiser,
    Carrier
}

public enum CombatRow
{
    Front = 0,
    Mid = 1,
    Back = 2
}

public enum WeaponCategory
{
    Direct,
    Indirect,
    StrikeCraft,
    Utility
}

public enum DamageType
{
    Kinetic,
    Energy
}

public enum TechBranch
{
    Military,
    Industry,
    Propulsion
}

public enum BuildingPlacement
{
    StationZone,
    AsteroidBelt,
    DeepSpace,
    StarOrbit,
    PlanetSlot
}

public sealed record ResourceCost(double Metal, double Crystal, double Deuterium);

public sealed class WeaponDef
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public WeaponCategory Category { get; init; }
    public DamageType DamageType { get; init; }
    public double DamagePerShot { get; init; }
    public int ShotsPerVolley { get; init; } = 1;
    public double CooldownSec { get; init; } = 1.0;
    public double Range { get; init; } = 100.0;
    public double Accuracy { get; init; } = 0.85;
    public double ShieldMultiplier { get; init; } = 1.0;
    public List<ShipClass> TargetPriorities { get; init; } = new();
    public string VfxType { get; init; } = "";
}

public sealed class ShipDef
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public ShipClass ShipClass { get; init; }
    public CombatRow CombatRow { get; init; }
    public int CommandPoints { get; init; }
    public double MaxHp { get; init; }
    public double MaxShield { get; init; }
    public double Armor { get; init; }
    public double EnergyResist { get; init; }
    public double CruiseSpeed { get; init; }
    public double WarpSpeed { get; init; }
    public double BuildTimeSec { get; init; }
    public double MiningRatePerSec { get; init; }
    public double EmergencyRetreatRatio { get; init; }
    public ResourceCost Cost { get; init; } = new(0, 0, 0);
    public List<string> Weapons { get; init; } = new();
    public bool UnlockedByDefault { get; init; }
    public double VisualScale { get; init; } = 1.0;
    public string AccentColor { get; init; } = "#38bdf8";
}

public sealed class TechDef
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public TechBranch Branch { get; init; }
    public int Tier { get; init; } = 1;
    public double ResearchCost { get; init; }
    public List<string> Prerequisites { get; init; } = new();
    public string Description { get; init; } = "";
    public List<string> UnlockShipIds { get; init; } = new();
    public List<string> UnlockBuildingIds { get; init; } = new();
}

public sealed class BuildingDef
{
    public string Id { get; init; } = "";
    public string Name { get; init; } = "";
    public BuildingPlacement Placement { get; init; }
    public double BuildTimeSec { get; init; }
    public ResourceCost Cost { get; init; } = new(0, 0, 0);
    public bool UnlockedByDefault { get; init; }
    public string Description { get; init; } = "";
}

internal sealed class WeaponsFile { public List<WeaponDef> Weapons { get; init; } = new(); }
internal sealed class ShipsFile { public List<ShipDef> Ships { get; init; } = new(); }
internal sealed class TechTreeFile { public List<TechDef> Technologies { get; init; } = new(); }
internal sealed class BuildingsFile { public List<BuildingDef> Buildings { get; init; } = new(); }

public sealed class GameDatabase
{
    public IReadOnlyDictionary<string, WeaponDef> Weapons { get; }
    public IReadOnlyDictionary<string, ShipDef> Ships { get; }
    public IReadOnlyDictionary<string, TechDef> Technologies { get; }
    public IReadOnlyDictionary<string, BuildingDef> Buildings { get; }

    public GameDatabase(
        Dictionary<string, WeaponDef> weapons,
        Dictionary<string, ShipDef> ships,
        Dictionary<string, TechDef> technologies,
        Dictionary<string, BuildingDef> buildings)
    {
        Weapons = weapons;
        Ships = ships;
        Technologies = technologies;
        Buildings = buildings;
    }

    public List<string> Validate()
    {
        var errors = new List<string>();

        foreach (var w in Weapons.Values)
        {
            if (string.IsNullOrWhiteSpace(w.Id)) errors.Add("Weapon has empty Id.");
            if (w.DamagePerShot <= 0) errors.Add($"Weapon '{w.Id}' must have positive DamagePerShot.");
            if (w.CooldownSec <= 0) errors.Add($"Weapon '{w.Id}' must have positive CooldownSec.");
        }

        foreach (var s in Ships.Values)
        {
            if (string.IsNullOrWhiteSpace(s.Id)) errors.Add("Ship has empty Id.");
            if (s.MaxHp <= 0) errors.Add($"Ship '{s.Id}' must have positive MaxHp.");
            if (s.EnergyResist < 0 || s.EnergyResist > 0.85)
                errors.Add($"Ship '{s.Id}' EnergyResist {s.EnergyResist} out of valid range [0, 0.85].");
            foreach (var wpnId in s.Weapons)
            {
                if (!Weapons.ContainsKey(wpnId))
                    errors.Add($"Ship '{s.Id}' references unknown weapon '{wpnId}'.");
            }
        }

        foreach (var t in Technologies.Values)
        {
            if (string.IsNullOrWhiteSpace(t.Id)) errors.Add("Technology has empty Id.");
            foreach (var pre in t.Prerequisites)
            {
                if (pre == t.Id)
                    errors.Add($"Tech '{t.Id}' cannot depend on itself.");
                else if (!Technologies.ContainsKey(pre))
                    errors.Add($"Tech '{t.Id}' references unknown prerequisite '{pre}'.");
            }
            foreach (var sid in t.UnlockShipIds)
            {
                if (!Ships.ContainsKey(sid))
                    errors.Add($"Tech '{t.Id}' unlocks unknown ship '{sid}'.");
            }
            foreach (var bid in t.UnlockBuildingIds)
            {
                if (!Buildings.ContainsKey(bid))
                    errors.Add($"Tech '{t.Id}' unlocks unknown building '{bid}'.");
            }
        }

        return errors;
    }
}

public static class GameDataLoader
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        ReadCommentHandling = JsonCommentHandling.Skip,
        AllowTrailingCommas = true,
        Converters = { new JsonStringEnumConverter(JsonNamingPolicy.CamelCase) }
    };

    public static GameDatabase LoadFromDirectory(string dataDirectory)
    {
        if (!Directory.Exists(dataDirectory))
            throw new DirectoryNotFoundException($"Data directory not found: {dataDirectory}");

        var weaponsFile = ReadJson<WeaponsFile>(Path.Combine(dataDirectory, "weapons.json"));
        var shipsFile = ReadJson<ShipsFile>(Path.Combine(dataDirectory, "ships.json"));
        var techFile = ReadJson<TechTreeFile>(Path.Combine(dataDirectory, "tech_tree.json"));
        var buildingsFile = ReadJson<BuildingsFile>(Path.Combine(dataDirectory, "buildings.json"));

        var db = new GameDatabase(
            ToUniqueDict(weaponsFile.Weapons, x => x.Id, "Weapon"),
            ToUniqueDict(shipsFile.Ships, x => x.Id, "Ship"),
            ToUniqueDict(techFile.Technologies, x => x.Id, "Technology"),
            ToUniqueDict(buildingsFile.Buildings, x => x.Id, "Building")
        );

        var errors = db.Validate();
        if (errors.Count > 0)
            throw new InvalidDataException("Game data validation failed:\n - " + string.Join("\n - ", errors));

        return db;
    }

    private static T ReadJson<T>(string path) where T : new()
    {
        var json = File.ReadAllText(path);
        return JsonSerializer.Deserialize<T>(json, JsonOptions) ?? new T();
    }

    private static Dictionary<string, T> ToUniqueDict<T>(IEnumerable<T> items, Func<T, string> keySelector, string label)
    {
        var dict = new Dictionary<string, T>(StringComparer.Ordinal);
        foreach (var item in items)
        {
            var key = keySelector(item);
            if (!dict.TryAdd(key, item))
                throw new InvalidDataException($"Duplicate {label} id detected: '{key}'.");
        }
        return dict;
    }
}
