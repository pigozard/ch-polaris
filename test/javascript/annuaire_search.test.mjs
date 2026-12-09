// Tests du moteur de recherche de l'annuaire (logique pure, sans navigateur).
// Lancés par test/integration/javascript_unit_test.rb, ou à la main : node --test test/javascript/
import { test } from "node:test"
import assert from "node:assert/strict"
import { searchUnits, matchedNeeds, isCrisisSearch } from "../../app/javascript/lib/annuaire_search.js"

const need = (label, keywords, crisis = false) => ({ label, keywords, crisis })
const BIPOLAR   = need("Troubles bipolaires", ["bipolaire", "humeur"])
const ADDICTION = need("Addictions", ["alcool", "addiction", "jeu", "drogue"])
const TEENS     = need("Adolescents", ["ado", "ados", "adolescent"])
const ANXIETY   = need("Anxiété", ["angoisse", "stress", "toc"])
const DEPRESS   = need("Dépression", ["depression"])
const PERINATAL = need("Périnatalité", ["enceinte", "maman"])
const CRISIS    = need("Crise et idées suicidaires", ["suicide", "suicidaire", "idees noires", "mourir", "crise"], true)

const unit = (name, type_label, needs = []) => ({ name, type_label, needs })
const UNITS = [
  unit("Centre Expert Capella", "Centre expert", [BIPOLAR]),
  unit("CSAPA Lyra", "CSAPA", [ADDICTION]),
  unit("CMP Électre", "CMP", [TEENS]),
  unit("HDJ Taygète", "Hôpital de jour", [TEENS]),
  unit("CMP Val-Nord", "CMP", [ANXIETY, DEPRESS]),
  unit("Unité Aube", "Psychiatrie périnatale", [PERINATAL]),
  unit("Urgences Psy Polaris", "Unité de crise", [CRISIS]),
  unit("Unité Persée", "Unité fermée", []),
]
const names = (query) => searchUnits(UNITS, query).map((u) => u.name)

test("une recherche vide ne filtre rien", () => {
  assert.equal(names("").length, UNITS.length)
})

test("R1 : pluriels et formes dérivées", () => {
  assert.deepEqual(names("bipolaires"), ["Centre Expert Capella"])
  assert.deepEqual(names("troubles bipolaires"), ["Centre Expert Capella"])
  assert.deepEqual(names("alcoolique"), ["CSAPA Lyra"])
  assert.deepEqual(names("addictions"), ["CSAPA Lyra"])
})

test("R1 : les mots courts restent exacts (jeu, ado, toc)", () => {
  assert.deepEqual(names("jeux"), [], "« jeux » n'est pas un mot-clé ici, « jeu » ne doit pas s'étendre")
  assert.ok(!names("adorable").includes("CMP Électre"))
  assert.deepEqual(names("toc"), ["CMP Val-Nord"])
})

test("R2 : une faute de frappe est tolérée sur les mots longs", () => {
  assert.deepEqual(names("alcol"), ["CSAPA Lyra"])
  assert.deepEqual(names("depresion"), ["CMP Val-Nord"])
})

test("en cours de frappe, un début de mot suffit", () => {
  assert.deepEqual(names("bipolair"), ["Centre Expert Capella"])
  assert.deepEqual(names("angoi"), ["CMP Val-Nord"])
})

test("accents et majuscules ignorés, nom ou type d'unité", () => {
  assert.deepEqual(names("persee"), ["Unité Persée"])
  assert.deepEqual(names("hopital de jour"), ["HDJ Taygète"])
})

test("R4 : « mon père est alcoolique » mène aux addictions, pas à la périnatalité", () => {
  assert.deepEqual(names("mon père est alcoolique"), ["CSAPA Lyra"])
})

test("une phrase avec des mots vides trouve le besoin", () => {
  assert.deepEqual(names("je suis enceinte"), ["Unité Aube"])
  assert.deepEqual(names("mon fils est ado"), ["CMP Électre", "HDJ Taygète"])
  assert.deepEqual(names("envie de mourir"), ["Urgences Psy Polaris"])
})

test("R7 : plusieurs mots se combinent quand c'est possible", () => {
  assert.deepEqual(names("CMP ado"), ["CMP Électre"])
})

test("R7 : sinon, chaque mot compte (crise d'angoisse)", () => {
  assert.deepEqual(names("crise d'angoisse").sort(), ["CMP Val-Nord", "Urgences Psy Polaris"])
})

test("R6 : une pastille de besoin (son libellé exact) trouve toutes les unités du besoin", () => {
  assert.deepEqual(names("Crise et idées suicidaires"), ["Urgences Psy Polaris"])
  assert.deepEqual(names("Adolescents"), ["CMP Électre", "HDJ Taygète"])
  assert.deepEqual(matchedNeeds(UNITS[6], "Crise et idées suicidaires").map((n) => n.label),
                   ["Crise et idées suicidaires"])
})

test("matchedNeeds indique pourquoi l'unité est proposée", () => {
  const capella = UNITS[0]
  assert.deepEqual(matchedNeeds(capella, "bipolaires").map((n) => n.label), ["Troubles bipolaires"])
  assert.deepEqual(matchedNeeds(capella, ""), [])
})

test("U4 : une recherche de crise est signalée, même avec des résultats", () => {
  assert.equal(isCrisisSearch(UNITS, "idées noires"), true)
  assert.equal(isCrisisSearch(UNITS, "suicidaires"), true)
  assert.equal(isCrisisSearch(UNITS, "bipolaire"), false)
})
