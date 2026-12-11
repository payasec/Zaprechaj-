# ZapRechaj

Site de recharge pour Haïti : diamants Free Fire, coins TikTok, recharges Digicel et Natcom, cartes cadeaux, stockage iCloud, USDT et Bitcoin. Les commandes arrivent sur WhatsApp.

## Les fichiers

| Fichier | Rôle |
| --- | --- |
| `index.html` | Le site public |
| `admin.html` | L'espace admin : produits, prix, WhatsApp, promo |
| `config.js` | L'adresse de la base Supabase (utilisé par les deux pages) |
| `supabase/schema.sql` | La structure de la base et ses règles de sécurité |
| `supabase/seed.sql` | Le catalogue de départ |
| `variantes/design-boutique-creole.html` | Un autre design, tout en créole (non utilisé) |

## Mettre en ligne sur Hostinger

Dépose **index.html, admin.html et config.js** ensemble dans le dossier `public_html` de zaprechaj.com.
Les trois fichiers doivent être dans le même dossier.

Le site est alors sur `https://zaprechaj.com` et l'admin sur `https://zaprechaj.com/admin.html`.

## Première connexion à l'admin

1. Ouvre `admin.html`, clique sur **Créer mon compte**, entre ton e-mail et un mot de passe.
2. Ouvre l'e-mail de confirmation reçu et clique sur le lien. Si une page d'erreur s'ouvre, ce n'est pas grave : le compte est confirmé.
3. Ton e-mail doit être ajouté dans la table `admins` de Supabase (Table Editor → admins → Insert row). Sans ça, le compte ne peut rien modifier.
4. Reviens sur `admin.html` et connecte-toi.

Pour éviter la page d'erreur à l'étape 2 : Supabase → Authentication → URL Configuration → Site URL = `https://zaprechaj.com/admin.html`.

## Ce que l'admin permet

- Changer le numéro WhatsApp et le bandeau promo.
- Modifier un produit : nom, catégorie, icône, couleur, note, packs et prix.
- Ajouter, cacher ou supprimer un produit, le marquer « Top vente ».
- Changer tous les prix d'une catégorie d'un coup (par exemple +5 % si le dollar monte).
- Changer son mot de passe.

Chaque changement est visible sur le site dès qu'on recharge la page.

## Sécurité

- Les visiteurs peuvent seulement **lire** le catalogue.
- Seuls les e-mails présents dans la table `admins` peuvent modifier (règles RLS dans `supabase/schema.sql`).
- La clé dans `config.js` est la clé publique « anon » : elle peut être dans le code sans danger.
- Ne mets jamais la clé `service_role` dans ces fichiers.

## Si la base ne répond pas

`index.html` garde une liste de produits de secours dans son code. Le site reste utilisable, avec ces prix-là.
