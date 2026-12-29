/* VII global location fields: searchable country selector + editable region/city suggestions. */
(() => {
  const catalog = {
    "India": {
      "Andhra Pradesh": ["Amaravati", "Visakhapatnam", "Vijayawada", "Guntur", "Tirupati"],
      "Delhi": ["New Delhi", "Delhi"],
      "Goa": ["Panaji", "Margao", "Vasco da Gama"],
      "Gujarat": ["Ahmedabad", "Surat", "Vadodara", "Rajkot", "Gandhinagar"],
      "Karnataka": ["Bengaluru", "Mysuru", "Mangaluru", "Hubballi", "Belagavi"],
      "Kerala": ["Thiruvananthapuram", "Kochi", "Kozhikode", "Thrissur"],
      "Madhya Pradesh": ["Bhopal", "Indore", "Gwalior", "Jabalpur"],
      "Maharashtra": ["Mumbai", "Pune", "Nagpur", "Nashik", "Thane"],
      "Rajasthan": ["Jaipur", "Jodhpur", "Udaipur", "Kota"],
      "Tamil Nadu": ["Chennai", "Coimbatore", "Madurai", "Tiruchirappalli"],
      "Telangana": ["Hyderabad", "Warangal", "Nizamabad"],
      "Uttar Pradesh": ["Lucknow", "Noida", "Ghaziabad", "Kanpur", "Varanasi"],
      "West Bengal": ["Kolkata", "Howrah", "Siliguri"]
    },
    "United States": {
      "California": ["Los Angeles", "San Francisco", "San Diego", "San Jose", "Sacramento"],
      "Florida": ["Miami", "Orlando", "Tampa", "Jacksonville"],
      "Illinois": ["Chicago", "Aurora", "Naperville"],
      "New York": ["New York City", "Buffalo", "Rochester", "Albany"],
      "Texas": ["Houston", "Austin", "Dallas", "San Antonio", "Fort Worth"],
      "Washington": ["Seattle", "Spokane", "Tacoma"]
    },
    "United Kingdom": {
      "England": ["London", "Manchester", "Birmingham", "Liverpool", "Leeds", "Bristol"],
      "Scotland": ["Edinburgh", "Glasgow", "Aberdeen"],
      "Wales": ["Cardiff", "Swansea", "Newport"],
      "Northern Ireland": ["Belfast", "Derry"]
    },
    "Canada": {
      "Alberta": ["Calgary", "Edmonton"], "British Columbia": ["Vancouver", "Victoria", "Surrey"],
      "Ontario": ["Toronto", "Ottawa", "Mississauga", "Hamilton"], "Quebec": ["Montreal", "Quebec City"]
    },
    "Australia": {
      "New South Wales": ["Sydney", "Newcastle", "Wollongong"], "Queensland": ["Brisbane", "Gold Coast", "Cairns"],
      "Victoria": ["Melbourne", "Geelong"], "Western Australia": ["Perth", "Bunbury"],
      "South Australia": ["Adelaide"], "Tasmania": ["Hobart"]
    },
    "United Arab Emirates": {"Abu Dhabi": ["Abu Dhabi"], "Dubai": ["Dubai"], "Sharjah": ["Sharjah"]},
    "Singapore": {"Central Region": ["Singapore"]},
    "New Zealand": {"Auckland": ["Auckland"], "Wellington": ["Wellington"], "Canterbury": ["Christchurch"]},
    "Germany": {"Bavaria": ["Munich", "Nuremberg"], "Berlin": ["Berlin"], "Hesse": ["Frankfurt"], "North Rhine-Westphalia": ["Cologne", "Düsseldorf"]},
    "France": {"Île-de-France": ["Paris"], "Provence-Alpes-Côte d'Azur": ["Marseille", "Nice"], "Auvergne-Rhône-Alpes": ["Lyon"]},
    "Japan": {"Tokyo": ["Tokyo"], "Osaka": ["Osaka"], "Hokkaido": ["Sapporo"], "Kyoto": ["Kyoto"]},
    "South Africa": {"Gauteng": ["Johannesburg", "Pretoria"], "Western Cape": ["Cape Town"], "KwaZulu-Natal": ["Durban"]},
    "Brazil": {"São Paulo": ["São Paulo"], "Rio de Janeiro": ["Rio de Janeiro"], "Brasília": ["Brasília"]}
  };
  const countries = ["Australia", "Brazil", "Canada", "France", "Germany", "India", "Japan", "New Zealand", "Singapore", "South Africa", "United Arab Emirates", "United Kingdom", "United States"];
  let seq = 0;
  const esc = value => String(value ?? "").replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
  const options = (values, selected) => values.map(v => `<option value="${esc(v)}"${v === selected ? " selected" : ""}>${esc(v)}</option>`).join("");
  function fields(country = "India", region = "", city = "", postalCode = "") {
    const id = `vii-location-${++seq}`;
    const list = catalog[country] || {};
    const regions = Object.keys(list);
    const cities = list[region] || [];
    const countryOptions = [...countries];
    if (country && !countryOptions.includes(country)) countryOptions.push(country);
    return `<div class="field"><label for="${id}-country">Country</label><select id="${id}-country" name="country" data-vii-country data-vii-location="${id}" required>${options(countryOptions, country)}</select></div>
      <div class="field"><label for="${id}-region">State / Region</label><input id="${id}-region" name="region" data-vii-region data-vii-location="${id}" list="${id}-regions" value="${esc(region)}" placeholder="Choose or enter region" autocomplete="address-level1"><datalist id="${id}-regions">${options(regions, region)}</datalist></div>
      <div class="field"><label for="${id}-city">City</label><input id="${id}-city" name="city" data-vii-city data-vii-location="${id}" list="${id}-cities" value="${esc(city)}" placeholder="Choose or enter city" autocomplete="address-level2"><datalist id="${id}-cities">${options(cities, city)}</datalist></div>
      <div class="field"><label for="${id}-postal">PIN / Postal code</label><input id="${id}-postal" name="postal_code" value="${esc(postalCode)}" required maxlength="16" autocomplete="postal-code" placeholder="Enter your PIN / postal code"></div>`;
  }
  function refresh(id) {
    const country = document.querySelector(`[data-vii-country][data-vii-location="${id}"]`);
    const region = document.querySelector(`[data-vii-region][data-vii-location="${id}"]`);
    const city = document.querySelector(`[data-vii-city][data-vii-location="${id}"]`);
    if (!country || !region || !city) return;
    const regions = Object.keys(catalog[country.value] || {});
    const regionList = document.getElementById(`${id}-regions`);
    const cityList = document.getElementById(`${id}-cities`);
    if (regionList) regionList.innerHTML = options(regions, region.value);
    const cities = (catalog[country.value] || {})[region.value] || [];
    if (cityList) cityList.innerHTML = options(cities, city.value);
  }
  document.addEventListener("change", event => {
    const target = event.target;
    if (target.matches("[data-vii-country], [data-vii-region]")) refresh(target.dataset.viiLocation);
  });
  window.VII_LOCATIONS = { fields, catalog };
})();
