using Godot;
using Godot.Collections;
using Paraverse.Sim.Models;
using Paraverse.Sim.World;

namespace Paraverse.Bridge;

public partial class SimBridge : Node
{
    [Signal]
    public delegate void SimUpdatedEventHandler(double simTime, double timeScale, bool isPaused);

    [Signal]
    public delegate void SpeedChangedEventHandler(double timeScale, bool isPaused);

    private readonly SimulationClock _clock = new();
    private GameDatabase? _database;
    private WorldState? _world;

    public bool IsInitialized => _world is not null;

    public override void _Ready()
    {
        var dataDir = ProjectSettings.GlobalizePath("res://data");
        try
        {
            _database = GameDataLoader.LoadFromDirectory(dataDir);
            _world = new WorldState(_database);
            GD.Print($"[Paraverse SimBridge] Loaded {_database.Ships.Count} ships, {_database.Weapons.Count} weapons, {_database.Technologies.Count} techs, {_database.Buildings.Count} buildings.");
            EmitSignal(SignalName.SpeedChanged, _clock.TimeScale, _clock.IsPaused);
            EmitSignal(SignalName.SimUpdated, _clock.ElapsedSimSeconds, _clock.TimeScale, _clock.IsPaused);
        }
        catch (Exception ex)
        {
            GD.PushError($"[Paraverse SimBridge] Failed to initialize simulation data from '{dataDir}': {ex.Message}");
        }
    }

    public override void _Process(double delta)
    {
        if (_world is null)
            return;

        int ticks = _clock.Advance(delta, dt => _world.Step(dt));
        if (ticks > 0)
        {
            EmitSignal(SignalName.SimUpdated, _clock.ElapsedSimSeconds, _clock.TimeScale, _clock.IsPaused);
        }
    }

    public void TogglePause()
    {
        _clock.IsPaused = !_clock.IsPaused;
        EmitSignal(SignalName.SpeedChanged, _clock.TimeScale, _clock.IsPaused);
    }

    public void SetPaused(bool paused)
    {
        _clock.IsPaused = paused;
        EmitSignal(SignalName.SpeedChanged, _clock.TimeScale, _clock.IsPaused);
    }

    public void SetTimeScale(double scale)
    {
        _clock.SetTimeScale(scale);
        if (_clock.IsPaused)
            _clock.IsPaused = false;
        EmitSignal(SignalName.SpeedChanged, _clock.TimeScale, _clock.IsPaused);
    }

    public bool IsPaused() => _clock.IsPaused;
    public double GetTimeScale() => _clock.TimeScale;
    public double GetElapsedSimTime() => _clock.ElapsedSimSeconds;

    public Dictionary GetResourcesSnapshot()
    {
        var dict = new Dictionary();
        if (_world is null)
            return dict;

        var r = _world.Resources;
        dict["metal"] = r.Metal;
        dict["crystal"] = r.Crystal;
        dict["deuterium"] = r.Deuterium;
        dict["tech_data"] = r.TechData;
        dict["metal_rate"] = r.MetalRatePerSec;
        dict["crystal_rate"] = r.CrystalRatePerSec;
        dict["deuterium_rate"] = r.DeuteriumRatePerSec;
        dict["tech_data_rate"] = r.TechDataRatePerSec;
        return dict;
    }

    public Dictionary GetDataSummary()
    {
        var dict = new Dictionary();
        if (_database is null)
            return dict;

        dict["ship_count"] = _database.Ships.Count;
        dict["weapon_count"] = _database.Weapons.Count;
        dict["tech_count"] = _database.Technologies.Count;
        dict["building_count"] = _database.Buildings.Count;
        return dict;
    }

    public Dictionary GetSystemSnapshot()
    {
        var dict = new Dictionary();
        if (_world is null || _database is null)
            return dict;

        var sys = _world.ActiveSystem;
        dict["id"] = sys.Id;
        dict["name"] = sys.Name;
        dict["star_radius"] = sys.StarRadius;
        dict["station_orbit_radius"] = sys.StationOrbitRadius;
        dict["station_x"] = sys.StationX;
        dict["station_z"] = sys.StationZ;
        dict["station_angle"] = sys.StationOrbitAngleRad;

        var planetsArr = new Godot.Collections.Array();
        foreach (var p in sys.Planets)
        {
            var pd = new Dictionary
            {
                ["id"] = p.Id,
                ["name"] = p.Name,
                ["kind"] = p.Kind,
                ["orbit_radius"] = p.OrbitRadius,
                ["radius"] = p.Radius,
                ["x"] = p.X,
                ["z"] = p.Z,
                ["has_ring"] = p.HasRing
            };
            planetsArr.Add(pd);
        }
        dict["planets"] = planetsArr;

        var fleetsArr = new Godot.Collections.Array();
        foreach (var f in sys.Fleets)
        {
            var unitsArr = new Godot.Collections.Array();
            int totalShips = 0;
            foreach (var u in f.Units)
            {
                totalShips += u.Count;
                _database.Ships.TryGetValue(u.ShipId, out var shipDef);
                var ud = new Dictionary
                {
                    ["ship_id"] = u.ShipId,
                    ["count"] = u.Count,
                    ["name"] = shipDef?.Name ?? u.ShipId,
                    ["ship_class"] = shipDef?.ShipClass.ToString() ?? "Frigate",
                    ["combat_row"] = shipDef?.CombatRow.ToString() ?? "Front",
                    ["visual_scale"] = shipDef?.VisualScale ?? 1.0,
                    ["accent_color"] = shipDef?.AccentColor ?? "#38bdf8"
                };
                unitsArr.Add(ud);
            }

            var fd = new Dictionary
            {
                ["id"] = f.Id,
                ["name"] = f.Name,
                ["faction"] = f.Faction,
                ["orbit_radius"] = f.OrbitRadius,
                ["x"] = f.X,
                ["y"] = f.OrbitY,
                ["z"] = f.Z,
                ["angle"] = f.OrbitAngleRad,
                ["angular_speed"] = f.AngularSpeedRadPerSec,
                ["total_ships"] = totalShips,
                ["units"] = unitsArr
            };
            fleetsArr.Add(fd);
        }
        dict["fleets"] = fleetsArr;

        return dict;
    }
}
