* `docker compose up`:
    - Si l'image n'existe pas (et donc le conteneur n'existe pas non plus):
        - construction de l'image à partir des fichiers actuels (modifications du compose.yml, Dockerfile et code source (copié via COPY) prises en compte), puis création et démarrage d'un conteneur
    - Si l'image existe mais pas le conteneur:
        - réutilisation de l'ancienne image (ignore les modifications du Dockerfile et du code source), puis création et démarrage d'un conteneur (modifications dans le compose.yml prises en compte)
    - Si l'image et le conteneur existent:
        - réutilisation de l'ancienne image et de l'ancien conteneur (sauf si le compose.yml a été modifié, auquel cas seul le conteneur est recréé).

* `docker compose up --build`:
    - Si l'image n'existe pas (et donc le conteneur n'existe pas non plus):
        - construction de l'image à partir des fichiers actuels (modifications du compose.yml, Dockerfile et code source (copié via COPY) prises en compte), puis création et démarrage d'un conteneur.
    - Si l'image existe mais pas le conteneur:
        - reconstruction de l'image en prenant en compte les modifications du Dockerfile et du code source (tout en réutilisant le cache Docker pour les étapes inchangées en amont), puis création et démarrage d'un conteneur (modifications dans le compose.yml prises en compte).
    - Si l'image et le conteneur existent:
        - reconstruction de l'image en prenant en compte les modifications du Dockerfile et du code source (en réutilisant le cache pour les étapes inchangées), puis suppression de l'ancien conteneur et création/démarrage d'un nouveau conteneur à jour.

* `docker compose build --no-cache && docker compose up`:
    - Quel que soit l'état existant (image et/ou conteneur présents ou absents):
        - reconstruction complète de l'image depuis zéro en ignorant totalement le cache Docker (retéléchargement de l'image de base, réexécution de tous les `RUN` comme `apt-get`, et recopie du code source), puis création et démarrage d'un conteneur neuf à jour (en remplaçant l'ancien s'il existait).
