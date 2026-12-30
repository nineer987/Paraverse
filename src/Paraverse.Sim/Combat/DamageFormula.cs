using Paraverse.Sim.Models;

namespace Paraverse.Sim.Combat;

public sealed record CombatShipSnapshot(
    string InstanceId,
    ShipClass ShipClass,
    CombatRow CurrentRow,
    double CurrentHp,
    double CurrentShield,
    double Armor,
    double EnergyResist)
{
    public bool IsAlive => CurrentHp > 0.0;
}

public sealed record DamageResult(double ShieldDamage, double HullDamage);

public static class DamageFormula
{
    public const double KineticArmorFloorRatio = 0.15;

    public static DamageResult ComputeHitDamage(
        WeaponDef weapon,
        double targetArmor,
        double targetEnergyResist,
        double currentShield)
    {
        double raw = Math.Max(0.0, weapon.DamagePerShot);
        double shieldDamage = 0.0;
        double remainingRaw = raw;

        if (currentShield > 0.0)
        {
            double shieldEffective = remainingRaw * Math.Max(0.1, weapon.ShieldMultiplier);
            if (shieldEffective <= currentShield)
            {
                return new DamageResult(shieldEffective, 0.0);
            }

            shieldDamage = currentShield;
            double consumedFraction = currentShield / shieldEffective;
            remainingRaw *= (1.0 - consumedFraction);
        }

        double hullDamage = weapon.DamageType switch
        {
            DamageType.Kinetic => Math.Max(remainingRaw - targetArmor, remainingRaw * KineticArmorFloorRatio),
            DamageType.Energy => remainingRaw * (1.0 - Math.Clamp(targetEnergyResist, 0.0, 0.85)),
            _ => remainingRaw
        };

        return new DamageResult(shieldDamage, Math.Max(0.0, hullDamage));
    }

    public static CombatShipSnapshot? SelectTarget(WeaponDef weapon, IReadOnlyList<CombatShipSnapshot> enemies)
    {
        var alive = enemies.Where(e => e.IsAlive).ToList();
        if (alive.Count == 0)
            return null;

        IEnumerable<CombatShipSnapshot> pool = alive;
        if (weapon.Category == WeaponCategory.Direct)
        {
            var frontmostRow = alive.Min(e => e.CurrentRow);
            pool = alive.Where(e => e.CurrentRow == frontmostRow);
        }

        var candidates = pool.ToList();
        foreach (var preferredClass in weapon.TargetPriorities)
        {
            var match = candidates
                .Where(c => c.ShipClass == preferredClass)
                .OrderBy(c => c.CurrentHp)
                .FirstOrDefault();
            if (match is not null)
                return match;
        }

        return candidates.OrderBy(c => c.CurrentHp).FirstOrDefault();
    }
}
