// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Mount a small Vue app on #vue-root if present
import { createApp } from "vue"

document.addEventListener("turbo:load", () => {
	const el = document.getElementById("vue-root")
	if (!el) return

	const App = {
		data() {
			return { message: "Hello from Vue 3 + Rails!" }
		},
		template: `<div class="vue-box">{{ message }}</div>`
	}

	createApp(App).mount(el)
})
