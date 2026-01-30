<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="fr" data-theme="dark">
<head>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.4.19/dist/full.min.css" rel="stylesheet" />
    <title>YouQuizz</title>
</head>
<body class="min-h-screen bg-slate-900 flex flex-col items-center justify-center p-4">

<div class="mb-8 text-center">
    <h1 class="text-5xl font-black italic text-primary">YouQuizz</h1>
    <p class="text-slate-500 uppercase tracking-[0.3em] text-xs mt-2">La plateforme de quiz ultime</p>
</div>

<div class="card w-full max-w-md bg-white/5 border border-white/10 shadow-2xl backdrop-blur-sm">
    <div class="card-body">

        <div id="loginSection">
            <h2 class="card-title text-white mb-6 text-2xl">Connexion</h2>
            <form action="login" method="POST" class="space-y-4">
                <div class="form-control">
                    <input type="text" name="username" placeholder="Pseudo" class="input input-bordered bg-black/20" required />
                </div>
                <div class="form-control">
                    <input type="password" name="password" placeholder="Mot de passe" class="input input-bordered bg-black/20" required />
                </div>
                <button type="submit" class="btn btn-primary w-full">Se connecter</button>
            </form>
            <div class="divider text-xs opacity-50 uppercase">Ou</div>
            <button onclick="toggleForm()" class="btn btn-outline btn-sm w-full">Créer un compte</button>
        </div>

        <div id="registerSection" class="hidden">
            <h2 class="card-title text-secondary mb-6 text-2xl">Nouveau compte</h2>
            <form action="register" method="POST" class="space-y-4">
                <div class="form-control">
                    <input type="text" name="reg_username" placeholder="Choisis un pseudo" class="input input-bordered border-secondary/30 bg-black/20" required />
                </div>
                <div class="form-control">
                    <input type="password" name="reg_password" placeholder="Mot de passe" class="input input-bordered border-secondary/30 bg-black/20" required />
                </div>
                <button type="submit" class="btn btn-secondary w-full">S'enregistrer</button>
            </form>
            <div class="divider text-xs opacity-50 uppercase">Déjà inscrit ?</div>
            <button onclick="toggleForm()" class="btn btn-outline btn-sm w-full">Retour au login</button>
        </div>

        <c:if test="${param.error == '1'}">
            <div class="alert alert-error py-2 text-xs mt-4">Identifiants incorrects</div>
        </c:if>
        <c:if test="${param.error == 'register'}">
            <div class="alert alert-error py-2 text-xs mt-4">Erreur lors de l'inscription</div>
        </c:if>
        <c:if test="${param.success == '1'}">
            <div class="alert alert-success py-2 text-xs mt-4">Compte créé ! Connecte-toi.</div>
        </c:if>
    </div>
</div>

<script>
    function toggleForm() {
        document.getElementById('loginSection').classList.toggle('hidden');
        document.getElementById('registerSection').classList.toggle('hidden');
    }
    // Si on revient d'une erreur d'inscription, on affiche le bon formulaire
    <c:if test="${param.error == 'register'}">toggleForm();</c:if>
</script>
</body>
</html>