const navigationScript = document.currentScript;
const siteRoot = new URL(navigationScript.dataset.root || "./", document.baseURI);

function createNavigationLink(label, path) {
	const link = document.createElement("a");
	link.href = new URL(path, siteRoot).href;
	link.textContent = label;

	if (new URL(link.href).pathname === window.location.pathname) {
		link.setAttribute("aria-current", "page");
	}

	const item = document.createElement("li");
	item.append(link);
	return item;
}

function addSharedLayout() {
	const layout = document.createElement("div");
	layout.className = "page-layout";

	const sidebar = document.createElement("aside");
	sidebar.className = "sidebar";

	const navigation = document.createElement("nav");
	navigation.setAttribute("aria-label", "Main navigation");

	const links = document.createElement("ul");
	links.append(
		createNavigationLink("Home", "index.html"),
		createNavigationLink("Design Documents", "design_docs.html"),
		createNavigationLink("Bibliography", "bibliography.html"),
		createNavigationLink("Contact Us", "contact_info.html"),
		createNavigationLink("Github Repository", "https://github.com/NullusAdest/SW1"),
		createNavigationLink("Downloads", "downloads.html")
	);
	navigation.append(links);
	sidebar.append(navigation);

	const siteContent = document.createElement("div");
	siteContent.className = "site-content";

	const header = document.createElement("header");
	header.className = "site-header";
	const title = document.createElement("h1");
	title.textContent = "Fraction Fling";
	header.append(title);

	const pageContent = document.createElement("main");
	pageContent.className = "page-content";
	while (document.body.firstChild) {
		pageContent.append(document.body.firstChild);
	}

	siteContent.append(header, pageContent);
	layout.append(sidebar, siteContent);
	document.body.append(layout);
}

if (document.readyState === "loading") {
	document.addEventListener("DOMContentLoaded", addSharedLayout, { once: true });
} else {
	addSharedLayout();
}
