// Moteur de recherche de l'annuaire : logique pure (ni DOM ni Stimulus), testée avec Node
// (test/javascript/annuaire_search.test.mjs).
//
// Une unité = { name, type_label, needs: [{ label, keywords, crisis }] }.
// Les mots-clés viennent de config/orientation.yml.

// Texte comparable : minuscules, sans accents, ponctuation remplacée par des espaces
// (« Dépression ! » → « depression », « crise d'angoisse » → « crise d angoisse »)
export const normalize = (str) => (str ?? "")
  .toLowerCase()
  .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
  .replace(/[^a-z0-9]+/g, " ")
  .trim()

// Mots qui ne portent pas le besoin (« mon fils est ado » → « fils », « ado »)
const STOPWORDS = new Set([
  "a", "au", "aux", "d", "de", "des", "du", "en", "et", "l", "la", "le", "les", "un", "une",
  "j", "je", "me", "m", "mon", "ma", "mes", "ton", "ta", "tes", "son", "sa", "ses",
  "il", "elle", "on", "nous", "vous", "est", "suis", "ai", "a", "pour", "avec", "pas", "plus"
])

const words = (query) => query.split(" ").filter((w) => w.length > 1 && !STOPWORDS.has(w))

// Distance d'édition limitée à 1 (une lettre en trop, en moins ou différente)
const withinOneEdit = (a, b) => {
  if (Math.abs(a.length - b.length) > 1) return false
  let i = 0, j = 0, edits = 0
  while (i < a.length && j < b.length) {
    if (a[i] === b[j]) { i++; j++; continue }
    if (++edits > 1) return false
    if (a.length > b.length) i++
    else if (a.length < b.length) j++
    else { i++; j++ }
  }
  return edits + (a.length - i) + (b.length - j) <= 1
}

// Un mot tapé correspond-il à un mot-clé d'un seul mot ?
// - mot identique ;
// - forme dérivée : « alcoolique » commence par « alcool » (mot-clé d'au moins 5 lettres :
//   les mots courts — ado, jeu, toc, rue — restent exacts) ;
// - début de mot en cours de frappe : « schizo » → « schizophrenie » (3 lettres au moins) ;
// - faute de frappe sur les mots longs : « alcol » → « alcool », « depresion » → « depression ».
const wordMatches = (word, keyword) =>
  word === keyword ||
  (keyword.length >= 5 && word.startsWith(keyword)) ||
  (word.length >= 3 && keyword.startsWith(word)) ||
  (word.length >= 5 && keyword.length >= 5 && withinOneEdit(word, keyword))

// Mot-clé de plusieurs mots (« idees noires ») : présent tel quel dans la phrase tapée
const phraseMatches = (query, keyword) => ` ${query} `.includes(` ${keyword} `)

const needMatchesWord = (need, word) =>
  need.keywords.some((k) => { const nk = normalize(k); return !nk.includes(" ") && wordMatches(word, nk) })

// Mot-clé de plusieurs mots présent dans la phrase, ou libellé exact du besoin (pastille cliquée)
const needMatchesPhrase = (need, query) =>
  normalize(need.label) === query ||
  need.keywords.some((k) => { const nk = normalize(k); return nk.includes(" ") && phraseMatches(query, nk) })

const nameWords = (unit) => normalize(`${unit.name} ${unit.type_label}`).split(" ")

// Le mot tapé désigne-t-il l'unité, par son nom ou son type (« cmp », « persee ») ?
const nameMatchesWord = (unit, word) => nameWords(unit).some((w) => w === word || (word.length >= 2 && w.startsWith(word)))

const unitMatchesWord = (unit, word) =>
  nameMatchesWord(unit, word) || (unit.needs || []).some((need) => needMatchesWord(need, word))

// Besoins de l'unité qui correspondent à la recherche (« Proposé pour : … »)
export const matchedNeeds = (unit, rawQuery) => {
  const query = normalize(rawQuery)
  if (!query) return []
  const ws = words(query)
  return (unit.needs || []).filter((need) =>
    needMatchesPhrase(need, query) || ws.some((w) => needMatchesWord(need, w)))
}

// Unités qui correspondent à la recherche.
// Tous les mots utiles doivent correspondre (« CMP ado » → le CMP pour adolescents) ;
// si aucune unité ne les réunit tous, chaque mot compte (« crise d'angoisse »).
export const searchUnits = (units, rawQuery) => {
  const query = normalize(rawQuery)
  if (!query) return units

  const fullName = (u) => normalize(`${u.name} ${u.type_label}`).includes(query)
  const phrase   = (u) => (u.needs || []).some((need) => needMatchesPhrase(need, query))
  // Mots utiles : ceux qui désignent au moins une unité (« mon », « père », « fils » sont ignorés)
  const useful = words(query).filter((w) => units.some((u) => unitMatchesWord(u, w)))

  const all = units.filter((u) =>
    fullName(u) || phrase(u) || (useful.length > 0 && useful.every((w) => unitMatchesWord(u, w))))
  if (all.length > 0) return all

  return units.filter((u) => useful.some((w) => unitMatchesWord(u, w)))
}

// La recherche correspond-elle à un besoin de crise (idées suicidaires…) ?
// Sert à afficher l'encadré d'urgence rouge même quand des unités sont trouvées.
export const isCrisisSearch = (units, rawQuery) =>
  units.some((u) => matchedNeeds(u, rawQuery).some((need) => need.crisis))
