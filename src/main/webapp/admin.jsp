<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="fr" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.4.19/dist/full.min.css" rel="stylesheet" />
    <title>Dashboard Admin | YouQuizz</title>
    <style>
        #filterSelect {
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 24 24' stroke='%23d926aa' %3E%3Cpath stroke-linecap='round' stroke-linejoin='round' stroke-width='2' d='M19 9l-7 7-7-7'%3E%3C/path%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 1rem center;
            background-size: 1.2em;
        }
        .glass-card {
            background: rgba(255, 255, 255, 0.03);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.1);
        }
    </style>
</head>
<body class="min-h-screen bg-slate-900 text-white flex flex-col">

<div class="navbar bg-slate-800 border-b border-white/10 px-4 md:px-12 py-3 shadow-2xl w-full">
    <div class="flex-1">
        <a href="hub" class="group flex items-center gap-2 transition-all">
            <div class="bg-secondary p-2 rounded-lg rotate-3 group-hover:rotate-0 transition-transform text-white shadow-lg shadow-secondary/20">
                <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6V4m0 2a2 2 0 100 4m0-4a2 2 0 110 4m-6 8a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4m6 6v10m6-2a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4" />
                </svg>
            </div>
            <span class="text-2xl font-black italic tracking-tighter text-white">ADMIN<span class="text-secondary ml-1">PANEL</span></span>
        </a>
    </div>
    <div class="flex-none gap-4">
        <a href="hub" class="btn btn-ghost btn-sm font-bold opacity-70 hover:opacity-100">Retour au Hub</a>
        <div class="badge badge-secondary p-3 font-bold uppercase tracking-tighter">${sessionScope.user.username}</div>
    </div>
</div>

<div class="max-w-7xl mx-auto px-6 py-12 w-full grid grid-cols-1 lg:grid-cols-4 gap-8">

    <div class="lg:col-span-6 space-y-6">
        <div class="lg:col-span-6 space-y-6">

            <%-- AFFICHAGE DES MESSAGES DE RETOUR --%>
            <c:if test="${not empty sessionScope.message}">
                <div class="alert ${sessionScope.messageType == 'success' ? 'alert-success' : 'alert-error'} shadow-lg mb-6 border-none text-white font-bold animate-bounce">
                    <svg xmlns="http://www.w3.org/2000/svg" class="stroke-current shrink-0 h-6 w-6" fill="none" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="${sessionScope.messageType == 'success' ? 'M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z' : 'M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z'}" />
                    </svg>
                    <span>${sessionScope.message}</span>
                </div>
                <%-- On efface le message après affichage pour qu'il ne revienne pas au prochain refresh --%>
                <c:remove var="message" scope="session" />
                <c:remove var="messageType" scope="session" />
            </c:if>

            <div class="glass-card rounded-3xl p-8">
            <h2 class="text-2xl font-black mb-8 flex items-center gap-3 italic">
                <span class="text-primary">#</span> CONFIGURATEUR DE QUIZ
            </h2>

            <form action="admin" method="POST" class="space-y-8">
                <input type="hidden" name="action" value="createQuiz">

                <%-- Header du Quiz --%>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6 bg-black/20 p-6 rounded-2xl border border-white/5">
                    <div class="form-control">
                        <label class="label"><span class="label-text font-bold uppercase text-[10px] opacity-50">Titre du Quiz</span></label>
                        <input type="text" name="title" placeholder="Ex: Culture Web" class="input input-bordered bg-slate-800" required />
                    </div>
                    <div class="form-control">
                        <label class="label"><span class="label-text font-bold uppercase text-[10px] opacity-50">Catégorie</span></label>
                        <select id="filterSelect" name="categoryId" class="select select-bordered bg-slate-800 font-bold">
                            <option value="1">🌍 Géographie</option>
                            <option value="2">🎬 Cinéma</option>
                            <option value="3">⚽ Sport</option>
                            <option value="4">🎮 Jeux Vidéo</option>
                            <option value="5">🧧 Animés</option>
                        </select>
                    </div>
                </div>

                <%-- Conteneur des Questions --%>
                <div id="questionsContainer" class="space-y-6">
                </div>

                <%-- Actions --%>
                <div class="flex flex-col gap-4 pt-6">
                    <button type="button" onclick="addQuestion()" class="btn btn-outline btn-primary border-dashed border-2">
                        ➕ Ajouter une question
                    </button>
                    <button type="submit" class="btn btn-primary btn-block text-lg font-black shadow-lg shadow-primary/20">
                        PUBLIER LE QUIZ
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        let questionCount = 0;

        function addQuestion() {
            questionCount++;
            const container = document.getElementById('questionsContainer');
            const qDiv = document.createElement('div');
            qDiv.className = "p-6 bg-white/5 border border-white/10 rounded-2xl relative animate-in fade-in slide-in-from-bottom-4 duration-300";
            qDiv.innerHTML = `
            <div class="flex justify-between items-center mb-4">
                <span class="badge badge-primary font-bold uppercase">Question #\${questionCount}</span>
                <button type="button" onclick="this.parentElement.parentElement.remove()" class="btn btn-ghost btn-xs text-error">Supprimer</button>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
                <div class="form-control">
                    <input type="text" name="q_statement_\${questionCount}" placeholder="Énoncé de la question" class="input input-bordered bg-slate-800" required />
                </div>
                <div class="form-control">
                    <input type="text" name="q_image_\${questionCount}" placeholder="URL de l'image (optionnel)" class="input input-bordered bg-slate-800" />
                </div>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-3 gap-3">
                <div class="join w-full">
                    <input type="radio" name="q_correct_\${questionCount}" value="0" class="join-item radio radio-success mt-3 mr-2" required checked />
                    <input type="text" name="q_opt1_\${questionCount}" placeholder="Option 1" class="join-item input input-bordered bg-slate-800 w-full" required />
                </div>
                <div class="join w-full">
                    <input type="radio" name="q_correct_\${questionCount}" value="1" class="join-item radio radio-success mt-3 mr-2" required />
                    <input type="text" name="q_opt2_\${questionCount}" placeholder="Option 2" class="join-item input input-bordered bg-slate-800 w-full" required />
                </div>
                <div class="join w-full">
                    <input type="radio" name="q_correct_\${questionCount}" value="2" class="join-item radio radio-success mt-3 mr-2" required />
                    <input type="text" name="q_opt3_\${questionCount}" placeholder="Option 3" class="join-item input input-bordered bg-slate-800 w-full" required />
                </div>
            </div>
            <input type="hidden" name="questionIds" value="\${questionCount}">
        `;
            container.appendChild(qDiv);
        }

        // Ajouter une première question par défaut
        addQuestion();
    </script>
</div>

</body>
</html>