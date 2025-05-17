// Function to parse European date formats (DD-MM-YYYY HH:MM:SS)
function parseEuropeanDate(dateString) {
    if (!dateString || typeof dateString !== 'string') {
        console.error("parseEuropeanDate: Input is not a valid string.", dateString);
        return NaN;
    }

    const parts = dateString.split(' ');
    const datePart = parts[0];
    const timePart = parts.length > 1 ? parts[1] : null;

    const dateComponents = datePart.split('-');
    if (dateComponents.length !== 3) {
        console.error("parseEuropeanDate: Date part does not have 3 components (DD-MM-YYYY).", datePart);
        return NaN;
    }

    const day = parseInt(dateComponents[0], 10);
    const month = parseInt(dateComponents[1], 10); // Month is 1-indexed from input
    const year = parseInt(dateComponents[2], 10);

    if (isNaN(day) || isNaN(month) || isNaN(year)) {
        console.error("parseEuropeanDate: Invalid day, month, or year.", day, month, year);
        return NaN;
    }

    let hours = 0;
    let minutes = 0;
    let seconds = 0;

    if (timePart) {
        const timeComponents = timePart.split(':');
        if (timeComponents.length >= 2) {
            hours = parseInt(timeComponents[0], 10);
            minutes = parseInt(timeComponents[1], 10);
            if (timeComponents.length === 3) {
                seconds = parseInt(timeComponents[2], 10);
            }
        } else {
            console.error("parseEuropeanDate: Time part format is incorrect (HH:MM or HH:MM:SS).", timePart);
            return NaN; // Or handle as 00:00:00 if only date is desired with malformed time
        }

        if (isNaN(hours) || isNaN(minutes) || isNaN(seconds)) {
            console.error("parseEuropeanDate: Invalid hours, minutes, or seconds.", hours, minutes, seconds);
            return NaN;
        }
    }

    // JavaScript Date month is 0-indexed (0 for January, 11 for December)
    // Create date in local timezone. If UTC is desired, use new Date(Date.UTC(year, month - 1, day, hours, minutes, seconds))
    const parsedDate = new Date(year, month - 1, day, hours, minutes, seconds);

    // Basic validation: check if the components resulted in a valid date
    // For example, 31-02-2023 would be an invalid date, new Date() might normalize it or result in issues.
    // This check confirms that what we put in matches what Date object understood for those specific fields.
    if (parsedDate.getFullYear() !== year ||
        parsedDate.getMonth() !== month - 1 ||
        parsedDate.getDate() !== day ||
        parsedDate.getHours() !== hours ||
        parsedDate.getMinutes() !== minutes ||
        parsedDate.getSeconds() !== seconds) {
        console.error("parseEuropeanDate: Date components resulted in an invalid or normalized date. Check for valid day/month combinations.", dateString, parsedDate);
        return NaN;
    }

    return parsedDate.getTime();
}

// window.launchDate is defined globally in index.template.html and filled by envsubst
function startCountdown() {
    const countdownElement = document.getElementById("countdown");

    if (!countdownElement) {
        console.error("Countdown element with ID 'countdown' not found.");
        return;
    }
    countdownElement.style.display = ''; // Reset display style

    // Use the parsing function
    const countDownDate = parseEuropeanDate(window.launchDate);

    if (isNaN(countDownDate)) {
        console.error("Invalid LAUNCH_DATE value or format. Expected DD-MM-YYYY or DD-MM-YYYY HH:MM:SS. Value:", window.launchDate);
        countdownElement.innerHTML = "Launching soon! (Invalid date)";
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