// window.launchDate is defined globally in index.template.html and filled by envsubst
function startCountdown() {
    // Use window.launchDate explicitly or just launchDate (will resolve to the global one)
    const countDownDate = new Date(window.launchDate).getTime();
    const countdownElement = document.getElementById("countdown");

    if (!countdownElement) {
        console.error("Countdown element with ID 'countdown' not found.");
        return;
    }

    // Ensure the element is visible, in case it was previously hidden
    countdownElement.style.display = ''; // Reset display style

    if (isNaN(countDownDate)) {
        console.error("Invalid LAUNCH_DATE value for new Date():", window.launchDate);
        // Provide user feedback directly in the countdown element
        countdownElement.innerHTML = "Launching soon! (Check date format)";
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