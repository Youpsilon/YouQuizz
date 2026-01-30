<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="fr" data-theme="dark">
<head>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.4.19/dist/full.min.css" rel="stylesheet" />
    <title>Résultats | YouQuizz</title>
</head>
<body class="min-h-screen bg-slate-900 text-white">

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

<div class="flex flex-col items-center p-6 space-y-8">
    <div class="max-w-md w-full bg-white/5 backdrop-blur-lg p-10 rounded-3xl border border-white/10 shadow-2xl text-center">
        <h1 class="text-5xl font-black mb-4 italic text-white">BRAVO !</h1>
        <p class="text-2xl text-primary font-bold uppercase tracking-widest">${sessionScope.user.username}</p>
        <div class="divider"></div>
        <p class="text-4xl font-black">${score} <span class="text-lg opacity-50">/ ${currentQuiz.questions.size()}</span></p>

        <div class="flex flex-col gap-3 mt-8">
            <a href="quiz?id=${quizId}" class="btn btn-primary rounded-xl font-bold">Rejouer ce quiz</a>
            <a href="hub" class="btn btn-outline border-white/20 text-white rounded-xl font-bold">Retour au catalogue</a>
        </div>
    </div>

    <%-- LEADERBOARD --%>
    <div class="max-w-md w-full bg-black/20 p-8 rounded-3xl border border-white/5">
        <h3 class="text-xs uppercase tracking-[0.3em] font-black opacity-40 mb-6 italic text-center">Top Joueurs</h3>
        <div class="space-y-3">
            <c:forEach var="p" items="${leaderboard}" varStatus="loop">
                <div class="flex justify-between items-center p-4 rounded-xl ${p.username == sessionScope.user.username ? 'bg-primary/20 border border-primary/30' : 'bg-white/5'}">
                    <div class="flex items-center gap-4">
                        <span class="text-lg font-black opacity-30">#${loop.index + 1}</span>
                        <span class="font-bold">${p.username}</span>
                    </div>
                    <span class="font-mono text-primary font-black">${p.totalScore} pts</span>
                </div>
            </c:forEach>
        </div>
    </div>
</div>

</body>
</html>