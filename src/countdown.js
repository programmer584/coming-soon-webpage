// const launchDate is defined in index.template.html and filled by envsubst
function startCountdown() {
    const countDownDate = new Date(launchDate).getTime();
    const countdownElement = document.getElementById("countdown");

    if (!countdownElement || isNaN(countDownDate)) {
        if(countdownElement) countdownElement.innerHTML = "Launching soon!";
        return;
    }
    const interval = setInterval(function() {
        const now = new Date().getTime();
        const distance = countDownDate - now;
        const days = Math.floor(distance / (1000 * 60 * 60 * 24));
        const hours = Math.floor((distance % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
        const minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60));
        const seconds = Math.floor((distance % (1000 * 60)) / 1000);
        countdownElement.innerHTML = `<span>${days}d</span> <span>${hours}h</span> <span>${minutes}m</span> <span>${seconds}s</span>`;
        if (distance < 0) {
            clearInterval(interval);
            countdownElement.innerHTML = "🎉 We've Launched! 🎉";
        }
    }, 1000);
}
document.addEventListener('DOMContentLoaded', () => {
    if (typeof launchDate !== 'undefined' && launchDate && launchDate !== "YYYY-MM-DD" && launchDate !== "DISABLE") {
        startCountdown();
    } else {
        const countdownElement = document.getElementById("countdown");
        if (countdownElement) countdownElement.style.display = 'none';
    }
});