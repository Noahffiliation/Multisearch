module.exports = {
	testEnvironment: "jsdom",
	clearMocks: true,
	collectCoverage: true,
	collectCoverageFrom: ["background.js", "script.js"],
	coverageDirectory: "coverage",
	coverageReporters: ["text", "lcov"],
	coverageThreshold: {
		global: {
			branches: 80,
			functions: 80,
			lines: 80,
			statements: 80,
		},
	},
};
