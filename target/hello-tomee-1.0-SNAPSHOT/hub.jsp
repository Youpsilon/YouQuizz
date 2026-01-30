<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="java.util.Collections" %>
<!DOCTYPE html>
<html lang="fr" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.4.19/dist/full.min.css" rel="stylesheet" />
    <title>YouQuizz | Accueil</title>
</head>
<body class="min-h-screen bg-slate-900 text-white">

<%-- Mélange aléatoire du catalogue côté serveur --%>
<%
    java.util.List<?> list = (java.util.List<?>) request.getAttribute("catalog");
    if (list != null) {
        java.util.Collections.shuffle(list);
    }
%>

<div class="navbar bg-slate-800 border-b border-white/10 px-4 md:px-12 py-3 shadow-2xl w-full">
    <div class="flex-1">
        <a href="hub" class="group flex items-center gap-2 transition-all">
            <div class="bg-primary p-2 rounded-lg rotate-3 group-hover:rotate-0 transition-transform text-white">
                <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
                </svg>
            </div>
            <span class="text-2xl font-black italic tracking-tighter text-white">YouQuizz</span>
        </a>
    </div>

    <div class="flex-none gap-6">
        <div class="hidden sm:flex flex-col items-end border-r border-white/10 pr-6">
            <div class="flex items-center gap-2">
                <span class="font-bold text-white">${sessionScope.user.username}</span>
                <c:if test="${sessionScope.user.role == 'ADMIN'}">
                    <span class="badge badge-secondary badge-sm font-bold text-[10px] tracking-widest uppercase">Admin</span>
                </c:if>
            </div>
            <div class="flex items-center gap-1 text-primary">
                <span class="text-xs font-black uppercase opacity-70">Total :</span>
                <span class="text-sm font-mono font-bold">${sessionScope.user.totalScore} pts</span>
            </div>
        </div>

        <div class="dropdown dropdown-end">
            <label tabindex="0" class="btn btn-ghost btn-circle avatar online placeholder">
                <div class="bg-neutral text-neutral-content rounded-full w-10 border-2 border-primary">
                    <span class="text-xl font-bold">${sessionScope.user.username.substring(0,1).toUpperCase()}</span>
                </div>
            </label>
            <ul tabindex="0" class="mt-3 z-[100] p-2 shadow-2xl menu menu-sm dropdown-content bg-slate-800 border border-white/10 rounded-box w-52">
                <li><a href="hub">🏠 Accueil</a></li>
                <c:if test="${sessionScope.user.role == 'ADMIN'}">
                    <li><a href="admin.jsp" class="text-secondary font-bold italic">🛠 Panel Admin</a></li>
                </c:if>
                <div class="divider my-0 opacity-20"></div>
                <li><a href="logout" class="text-error font-bold">🚪 Déconnexion</a></li>
            </ul>
        </div>
    </div>
</div>

<div class="max-w-6xl mx-auto px-6 pb-12 pt-12">
    <div class="flex flex-col md:flex-row md:items-end justify-between gap-6 mb-12">
        <div>
            <h1 class="text-4xl font-black italic">Salut, <span class="text-primary">${sessionScope.user.username}</span> !</h1>
            <p class="opacity-50 uppercase tracking-widest text-xs mt-1">Prêt pour un nouveau défi ? Choisis un quiz ci-dessous.</p>
        </div>

        <%-- Barre de recherche et Filtre --%>
        <div class="flex flex-col sm:flex-row gap-4 w-full md:w-auto">
            <div class="relative">
                <input type="text" id="searchInput" placeholder="Rechercher un quiz..."
                       class="input input-bordered bg-white/5 border-white/10 focus:border-primary w-full sm:w-64 pl-10" />
                <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 absolute left-3 top-3.5 opacity-30" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
                </svg>
            </div>

            <select id="filterSelect" class="select select-bordered bg-white/5 border-white/10 focus:border-primary text-sm">
                <option value="all">Tous les thèmes</option>
                <option value="Géographie">Géographie</option>
                <option value="Cinéma">Cinéma</option>
                <option value="Jeux Vidéo">Jeux Vidéo</option>
                <option value="Sport">Sport</option>
                <option value="Animés">Animés</option>
            </select>
        </div>
    </div>

    <div class="flex items-center justify-between mb-8">
        <h2 class="text-2xl font-bold border-l-4 border-primary pl-4">Catalogue des Quiz</h2>
        <div id="quizCounter" class="badge badge-outline opacity-50">${catalog.size()} Quiz disponibles</div>
    </div>

    <%-- Grille des Quiz --%>
    <div id="quizGrid" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
        <c:forEach var="q" items="${catalog}">
            <div class="quiz-card card bg-white/5 border border-white/10 backdrop-blur-md hover:bg-white/10 hover:border-primary/50 transition-all cursor-pointer group shadow-xl relative"
                 data-title="${q.title.toLowerCase()}"
                 data-theme="${q.theme}">

                    <%-- BOUTON SUPPRIMER (Admin uniquement) --%>
                <c:if test="${sessionScope.user.role == 'ADMIN'}">
                    <div class="absolute top-4 right-4 z-20">
                        <form action="admin" method="POST" onsubmit="return confirm('🚨 Supprimer définitivement ce quiz ?');">
                            <input type="hidden" name="action" value="deleteQuiz">
                            <input type="hidden" name="quizId" value="${q.id}">
                            <button type="submit"
                                    class="btn btn-circle btn-xs bg-black/40 border-none text-error hover:bg-error hover:text-white transition-all shadow-lg backdrop-blur-md">
                                <svg xmlns="http://www.w3.org/2000/svg" class="h-3 w-3" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                                </svg>
                            </button>
                        </form>
                    </div>
                </c:if>
                <div class="card-body">
                    <div class="flex justify-between items-start">
                        <div class="badge badge-outline badge-sm mb-2 opacity-50 uppercase font-bold text-[10px] theme-tag">${q.theme}</div>
                    </div>
                    <h2 class="card-title text-white group-hover:text-primary transition-colors text-xl font-black title-text">
                            ${q.title}
                    </h2>
                    <p class="text-sm opacity-60 mt-2">
                        Testez vos connaissances sur ce thème avec nos questions sélectionnées.
                    </p>
                    <div class="card-actions justify-between items-center mt-6">
                        <span class="text-xs font-mono opacity-40">${q.questions.size()} Questions</span>
                        <a href="quiz?id=${q.id}" class="btn btn-primary btn-sm rounded-lg px-6 font-bold">Lancer</a>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>

    <%-- Message si aucun résultat --%>
    <div id="noResults" class="hidden text-center py-20">
        <div class="text-6xl mb-4 opacity-20">🔎</div>
        <h3 class="text-2xl font-bold opacity-50">Aucun quiz ne correspond à votre recherche</h3>
    </div>

    <style>
        /* Style pour le menu de sélection personnalisé */
        #filterSelect {
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 24 24' stroke='%23641ae6' %3E%3Cpath stroke-linecap='round' stroke-linejoin='round' stroke-width='2' d='M19 9l-7 7-7-7'%3E%3C/path%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 1rem center;
            background-size: 1.2em;
            transition: all 0.3s ease;
        }

        #filterSelect:focus {
            box-shadow: 0 0 15px rgba(100, 26, 230, 0.2);
        }

        /* Style pour les options (selon le navigateur, le support peut varier) */
        #filterSelect option {
            background-color: #1e293b; /* slate-800 */
            color: white;
            padding: 10px;
        }
    </style>
</div>

<script>
    const searchInput = document.getElementById('searchInput');
    const filterSelect = document.getElementById('filterSelect');
    const quizCards = document.querySelectorAll('.quiz-card');
    const noResults = document.getElementById('noResults');
    const quizCounter = document.getElementById('quizCounter');

    function filterQuizzes() {
        const searchTerm = searchInput.value.toLowerCase();
        const selectedTheme = filterSelect.value;
        let visibleCount = 0;

        quizCards.forEach(card => {
            const title = card.getAttribute('data-title');
            const theme = card.getAttribute('data-theme');

            const matchesSearch = title.includes(searchTerm);
            // On vérifie si le thème correspond ou si on est sur "Tous les thèmes"
            // Note: On utilise includes pour capter "Drapeaux #1" si le filtre est "Drapeaux"
            const matchesFilter = selectedTheme === 'all' || theme.includes(selectedTheme);

            if (matchesSearch && matchesFilter) {
                card.style.display = 'flex';
                visibleCount++;
            } else {
                card.style.display = 'none';
            }
        });

        // Mise à jour de l'affichage
        noResults.classList.toggle('hidden', visibleCount > 0);
        quizCounter.textContent = visibleCount + " Quiz trouvé(s)";
    }

    searchInput.addEventListener('input', filterQuizzes);
    filterSelect.addEventListener('change', filterQuizzes);
</script>

</body>
</html>