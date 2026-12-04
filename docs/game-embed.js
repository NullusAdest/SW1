const gameButton = document.querySelector(".game");

gameButton.addEventListener("click", () => {
	const gameFrame = document.createElement("iframe");
	gameFrame.className = "game-frame";
	gameFrame.src = "https://downloads.reescodes.net/release/web/Fraction_Fling_web.html";
	gameFrame.title = "Fraction Fling game";
	gameFrame.width = "1156";
	gameFrame.height = "647";
	gameFrame.allowFullscreen = true;

	gameButton.closest("section").replaceChildren(gameFrame);
});