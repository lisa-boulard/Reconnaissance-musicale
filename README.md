Projet réalisé à 3 :
Vidéo :
https://github.com/user-attachments/assets/d49340c5-9387-4093-aa72-7d97d95f7723
Rapport : 
[Rapport_Traitement_du_signal.pdf](https://github.com/user-attachments/files/35514292/Rapport_Traitement_du_signal.pdf)

# Reconnaissance musicale par empreintes audio

Systeme de type Shazam (Wang 2003) : spectrogramme, carte de constellation, paires de pics,
index inverse, alignement temporel par histogramme des delta, decision par seuil.

## Prerequis
- Matlab avec la Signal Processing Toolbox (R2020b ou plus : `readlines`, `uifigure`).
- `ffmpeg` dans le PATH, uniquement pour les degradations MP3.
- Corpus FMA (`fma_small`) dans `fma_small/` (non fourni). Les morceaux utilises sont listes dans `liste_morceaux.txt`.

## Fonctions (une par etape)
| Fichier | Role |
|---|---|
| `parametres.m` | parametres uniques (indexation et identification) |
| `charger_audio.m` | etape 1 : lecture, mono, 8 kHz (anti-repliement inclus) |
| `spectrogramme_db.m` | etape 2 : STFT en dB |
| `detecter_pics.m` | etape 3 : maxima locaux + quota par bande |
| `creer_cles.m` | etape 4 : paires ancre-cible -> cles entieres |
| `calculer_empreinte.m` | chaine commune indexation / identification |
| `creer_index.m` | etape 5 : index inverse trie par cle |
| `identifier.m` | histogramme des delta, score, decision |
| `seuil_calibre.m` / `seuil_theorique.m` | seuil sur negatives / seuil de Poisson |
| `degrader_mp3.m` | extrait degrade en MP3 (ffmpeg) |
| `ajouter_degradation.m` | bruit blanc, brouhaha, passe-bande, reverberation |
| `liste_base.m` | lit les chemins de la base dans `liste_morceaux.txt` |

## Programmes par ordre
1. `tests_unitaires.m` : teste chaque fonction isolement.
2. `principal.m` : etapes 1 a 3 sur `morceau.mp3`.
3. `test_chaine.m` : jalon, pic net dans l'histogramme des delta.
4. `question2_tableau.m`, `question2_filtrage.m`, `question3_voisinage.m`, `question4_survie_paires.m`.
5. `evaluation.m` : evaluation complete (cree `index_demo.mat` et `liste_morceaux.txt`).
6. `evaluation_degradations.m` : brouhaha, passe-bande, reverberation (apres `evaluation.m`).
8. `demo_micro.m` : demonstration en direct.
9. `interface_parametres.m` : interface de parametrage (bonus).
com/user-attachments/files/35513111/Rapport_Traitement_du_signal.pdf)

