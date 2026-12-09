// C11 : repère sonore et vibration de la cohérence cardiaque, pour pratiquer les yeux fermés.
// Logique pure (testée par test/javascript/breath_cue.test.mjs) : le contrôleur breathing joue les sons.

// Chaque repère : des notes douces (sinus, fréquence de départ → d'arrivée, en Hz)
// et un motif de vibration (millisecondes : vibre, pause, vibre…).
export const CUES = {
  inhale: { tones: [{ from: 392, to: 523, at: 0, dur: 0.9, gain: 0.12 }], vibrate: [60] },               // monte
  exhale: { tones: [{ from: 392, to: 294, at: 0, dur: 0.9, gain: 0.12 }], vibrate: [40, 80, 40] },       // descend
  end:    { tones: [{ from: 523, to: 523, at: 0, dur: 0.7, gain: 0.1 },
                    { from: 392, to: 392, at: 0.35, dur: 1.2, gain: 0.1 }], vibrate: [200, 100, 200] }
}

// La phase qui appelle un repère : inspiration ou expiration pendant la séance, puis la fin.
// En préparation, en pause ou au repos : aucune.
export function cuePhase(state, phaseName) {
  if (state === "run") return phaseName
  if (state === "done") return "end"
  return null
}

// Le repère à jouer quand on passe de la phase « previous » à la phase « current » (ou null)
export function nextCue(previous, current) {
  if (!current || current === previous) return null
  return current
}
