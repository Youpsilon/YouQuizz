<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="fr" data-theme="dark">
<head>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.4.19/dist/full.min.css" rel="stylesheet" />
    <title>YouQuizz</title>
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

<div class="max-w-3xl mx-auto px-4 pt-12">
    <c:set var="q" value="${currentQuiz.questions[currentQuestionIndex]}" />

    <div class="flex justify-between items-end mb-2 px-1">
        <div>
            <span class="text-xs uppercase opacity-50 block mb-1">Progression</span>
            <span class="font-black text-xl">${currentQuestionIndex + 1} / ${currentQuiz.questions.size()}</span>
        </div>
        <div class="text-right">
            <span class="text-xs uppercase opacity-50 block mb-1 text-primary">Score actuel</span>
            <span class="font-black text-2xl text-primary">${sessionScope.score} pts</span>
        </div>
    </div>

    <progress class="progress progress-primary w-full h-3 mb-8 shadow-inner" value="${currentQuestionIndex + 1}" max="${currentQuiz.questions.size()}"></progress>

    <div class="card bg-white/5 border border-white/10 p-8 shadow-2xl backdrop-blur-sm">

        <c:if test="${not empty q.imageUrl}">
            <div class="flex justify-center mb-8">
                <div class="relative group">
                    <div class="absolute -inset-1 bg-gradient-to-r from-primary to-secondary rounded-2xl blur opacity-25 group-hover:opacity-50 transition duration-1000"></div>
                    <img src="${q.imageUrl}" alt="Illustration Quiz"
                         class="relative rounded-xl border border-white/10 max-h-56 object-contain shadow-2xl bg-black/20 p-2">
                </div>
            </div>
        </c:if>

        <h2 class="text-3xl font-bold mb-8 leading-tight text-center">${q.statement}</h2>

        <form id="quizForm" action="quiz" method="POST" class="flex flex-col gap-4">
            <c:forEach var="opt" items="${q.options}" varStatus="status">
                <button type="button"
                        id="opt-${status.index}"
                        onclick="handleSelect(${status.index}, ${q.correctAnswerIndex})"
                        class="btn btn-lg justify-start text-left normal-case
                       bg-white/5 border-white/10 text-white
                       hover:bg-white/15 hover:border-primary/60
                       transition-colors duration-200 shadow-lg h-auto py-4">

                        <%-- Le chiffre reste blanc avec son fond translucide --%>
                    <span class="w-10 h-10 rounded-full bg-white/10 flex items-center justify-center mr-4 text-sm font-bold text-white">
                            ${status.index + 1}
                    </span>

                        <%-- Le texte de l'option reste blanc --%>
                    <span class="flex-1 font-medium text-white">${opt}</span>
                </button>
            </c:forEach>
            <input type="hidden" name="answer" id="answerInput">
        </form>
    </div>
</div>

<script>
    function handleSelect(index, correct) {
        const btns = document.querySelectorAll('#quizForm button');

        // 1. Désactiver les interactions immédiatement
        btns.forEach(b => {
            b.style.pointerEvents = 'none';
            // On retire les effets de hover pour figer l'état visuel
            b.classList.remove('hover:bg-white/15', 'hover:border-primary/60');
        });

        const selected = document.getElementById('opt-' + index);
        const correctBtn = document.getElementById('opt-' + correct);

        // 2. Logique de coloration
        if (index === correct) {
            // C'est JUSTE : On met le bouton en VERT
            selected.classList.remove('bg-white/5', 'border-white/10');
            selected.classList.add('bg-success', 'border-success', 'text-white', 'shadow-[0_0_20px_rgba(34,197,94,0.4)]');
        } else {
            // C'est FAUX : On met le bouton sélectionné en ROUGE
            selected.classList.remove('bg-white/5', 'border-white/10');
            selected.classList.add('bg-error', 'border-error', 'text-white', 'shadow-[0_0_20px_rgba(239,68,68,0.4)]');

            // Et on montre quand même la bonne réponse en VERT pour ne pas frustrer le joueur
            correctBtn.classList.remove('bg-white/5', 'border-white/10');
            correctBtn.classList.add('bg-success', 'border-success', 'text-white');
        }

        // 3. Envoi du formulaire après un court délai pour voir le résultat
        document.getElementById('answerInput').value = index;
        setTimeout(() => {
            document.getElementById('quizForm').submit();
        }, 1200);
    }
</script>
</body>
</html>