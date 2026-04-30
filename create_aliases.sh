
# Paramètres : 1=NomProjet, 2=AliasRoot, 3=AliasSrc
PROJECT_NAME=$1
ALIAS_ROOT=$2
ALIAS_SRC=$3
PACKAGE="com.example.${PROJECT_NAME,,}"
SOURCE_PATH="app/src/main/java/com/example/${PROJECT_NAME,,}"

# 7. Ajout des alias dans .bashrc
echo "alias $ALIAS_ROOT='cd $(pwd)'" >> ~/.bashrc
echo "alias $ALIAS_SRC='cd $(pwd)/$SOURCE_PATH'" >> ~/.bashrc

echo "Projet $PROJECT_NAME configuré. Relance ton terminal ou 'source ~/.bashrc' pour activer les alias."
