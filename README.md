# VII — Global Fitness Identity (Design Prototype)

A responsive static homepage and four-workspace visual showcase for VII.

## Files
- `index.html` — homepage and workspace showcase
- `styles.css` — complete visual styling, responsive layout and animations
- `app.js` — lightweight navigation interactions
- `vercel.json` — static deployment configuration
- `.gitignore` — common local files to exclude

## Run locally
Open `index.html` in a browser.

## Deploy with GitHub + Vercel
1. Create a new GitHub repository.
2. Upload all files and folders from this project.
3. Import the repository into Vercel.
4. Choose **Other** as the framework preset if prompted.
5. Leave the build command empty and the output directory as `.`.
6. Deploy.

## Important: authentication and database
This is a **design prototype**, not the complete production VII application. The sign-in areas are visual entry points only. It does not include the existing Supabase authentication, role routing, database operations, trainer approval workflows, or private dashboard functionality.

Do not overwrite the current live application with this prototype if you need those features. To produce a complete working GitHub project with the existing login and Supabase features preserved, start from the latest source ZIP/repository export and merge this design into it.
