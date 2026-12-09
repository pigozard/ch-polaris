// C11 : repère sonore et vibration de la cohérence cardiaque (logique pure, sans navigateur).
import { test } from "node:test"
import assert from "node:assert/strict"
import { cuePhase, nextCue, CUES } from "../../app/javascript/lib/breath_cue.js"

test("la phase qui compte pour le repère : seulement pendant la séance, et la fin", () => {
  assert.equal(cuePhase("run", "inhale"), "inhale")
  assert.equal(cuePhase("run", "exhale"), "exhale")
  assert.equal(cuePhase("done", "exhale"), "end")
  for (const state of ["idle", "prep", "paused"]) assert.equal(cuePhase(state, "inhale"), null)
})

test("un repère à chaque changement de phase, jamais deux fois de suite", () => {
  assert.equal(nextCue(null, "inhale"), "inhale")      // fin de la préparation : première inspiration
  assert.equal(nextCue("inhale", "exhale"), "exhale")
  assert.equal(nextCue("exhale", "inhale"), "inhale")
  assert.equal(nextCue("exhale", "end"), "end")
  assert.equal(nextCue("inhale", "inhale"), null)      // même phase : pas de repère à chaque image
  assert.equal(nextCue("inhale", null), null)          // pause ou arrêt : silence
})

test("après une pause, la reprise ne rejoue pas la phase en cours", () => {
  // en pause, on garde la dernière phase jouée : la reprise retombe sur la même
  assert.equal(nextCue("exhale", "exhale"), null)
})

test("inspiration et expiration se distinguent à l'oreille et au toucher", () => {
  assert.ok(CUES.inhale.tones[0].to > CUES.inhale.tones[0].from, "l'inspiration monte")
  assert.ok(CUES.exhale.tones[0].to < CUES.exhale.tones[0].from, "l'expiration descend")
  assert.notDeepEqual(CUES.inhale.vibrate, CUES.exhale.vibrate)
  assert.ok(CUES.end.tones.length >= 2)
  for (const cue of Object.values(CUES)) {
    for (const tone of cue.tones) assert.ok(tone.gain <= 0.2, "un son discret")
  }
})
