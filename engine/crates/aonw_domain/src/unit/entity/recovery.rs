use super::Unit;

impl Unit {
    /// Applies authoritative health recovery while preserving all standing work.
    /// Full health uses the canonical absent-health representation.
    #[must_use]
    pub fn after_health_recovery(&self, hit_points: Option<u32>) -> Self {
        let mut updated = self.clone();
        updated.hit_points = hit_points;
        updated
    }
}
