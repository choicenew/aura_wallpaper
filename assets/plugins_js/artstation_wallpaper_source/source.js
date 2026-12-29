const PLUGIN_ID = 'community.source.artstation';
const PLUGIN_NAME = 'ArtStation';
const PLUGIN_VERSION = '1.0.16';
const BASE_URL = 'https://www.artstation.com';

const DEFAULT_USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

const DEFAULT_HEADERS = {
  'authority': 'www.artstation.com',
  'accept': 'application/json, text/plain, */*',
  'accept-language': 'en-US,en;q=0.9',
  'user-agent': DEFAULT_USER_AGENT
};

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: 'ArtStation artwork source (API mode)',
    author: 'Community',
    icon: 'https://www.artstation.com/assets/favicon.ico',
    languages: ['en'],
    default_language: 'en'
  };
}

function init(context) {}

function getConfigSchema() {
  return [
    {
      key: 'base_url',
      type: 'text',
      label: 'Base URL',
      default: 'https://www.artstation.com',
      hint: 'ArtStation base URL'
    },
    {
      key: 'headers',
      type: 'hidden',
      default: {
        'user-agent': DEFAULT_USER_AGENT,
        'accept': 'application/json, text/plain, */*',
        'accept-language': 'en-US,en;q=0.9',
        'accept-encoding': 'gzip, deflate, br'
      }
    },
    {
      key: 'sorting',
      type: 'text',
      label: 'Sorting',
      default: 'trending',
      hint: 'Sort order: recent, trending, popular'
    },
    {
      key: 'is_nsfw',
      type: 'bool',
      label: 'Allow NSFW',
      default: false
    },
    {
      key: 'login_url',
      type: 'login_button',
      default: 'https://www.artstation.com/login'
    },
    {
      key: 'auth_interception',
      type: 'hidden',
      default: {
        url_contains: 'artstation.com',
        cookies: ['auth_token', 'remember_user_token'],
        mode: 'cookie'
      }
    },
    {
      key: 'max_preload',
      type: 'number',
      label: 'Max Preload Count',
      default: 5,
      hint: 'Limit to avoid blocking (0 = system default)'
    }
  ];
}

function parseJsonBody(response) {
  let body = response ? (response.data != null ? response.data : response.body) : null;
  if (typeof body === 'string' && body !== '') {
    try {
      body = JSON.parse(body);
    } catch (_) {
      body = null;
    }
  }
  return body;
}

function toLargeImageUrl(rawUrl) {
  let largeUrl = String(rawUrl)
    .replace(/smaller_square/g, 'large')
    .replace(/squares/g, 'large');
  largeUrl = largeUrl.replace(/\/\d{14}\/large/g, '/large');
  return largeUrl;
}

async function search(query, page, options) {
  const q = query != null ? String(query) : '';
  const p = (page != null && page > 0) ? Number(page) : 1;
  const cfg = (options && options.config) ? options.config : (options || {});
  const baseUrl = (cfg.base_url && String(cfg.base_url).trim() !== '') ? String(cfg.base_url).trim().replace(/\/+$/, '') : BASE_URL;
  const sorting = (cfg.sorting && String(cfg.sorting).trim() !== '') ? String(cfg.sorting).trim() : 'trending';

  if (q.indexOf('author:') !== 0) {
    let url = baseUrl + '/api/v2/search/projects.json?page=' + String(p) + '&per_page=30&sorting=' + encodeURIComponent(sorting);
    if (q !== '' && q !== 'ArtStation') {
      url = baseUrl + '/api/v2/search/projects.json?page=' + String(p) + '&per_page=30&sorting=date&query=' + encodeURIComponent(q);
    }

    const searchResponse = await pyroNet.request({
      url: url,
      method: 'GET',
      headers: DEFAULT_HEADERS
    });

    const status = searchResponse ? (searchResponse.status != null ? searchResponse.status : searchResponse.statusCode) : 0;
    if (status !== 200) return [];

    const jsonData = parseJsonBody(searchResponse);
    const projects = jsonData ? jsonData.data : null;
    if (!Array.isArray(projects) || projects.length === 0) return [];

    const results = [];
    for (let i = 0; i < projects.length; i++) {
      const project = projects[i] || {};
      const hashId = project.hash_id;
      const rawUrl = project.smaller_square_cover_url != null ? project.smaller_square_cover_url : project.cover_url;

      if (hashId != null && rawUrl != null && String(rawUrl) !== '') {
        const largeUrl = toLargeImageUrl(rawUrl);
        const userObj = project.user || {};
        const username = userObj.username;

        results.push({
          id: hashId,
          url: largeUrl,
          thumbnail: rawUrl,
          title: project.title != null ? project.title : 'Untitled',
          originUrl: project.permalink != null ? project.permalink : largeUrl,
          author: userObj.full_name != null ? userObj.full_name : 'Unknown',
          authorAvatar: userObj.medium_avatar_url != null ? userObj.medium_avatar_url : '',
          httpHeaders: {
            'Referer': 'https://www.artstation.com/',
            'User-Agent': DEFAULT_USER_AGENT
          },
          authorUrl: username != null ? ('https://www.artstation.com/' + String(username)) : '',
          tags: [project.title != null ? project.title : 'ArtStation']
        });
      }
    }
    return results;
  } else {
    const authorName = q.substring(7);
    const fullUrl = baseUrl + '/api/v2/search/users.json?query=' + encodeURIComponent(authorName) + '&page=' + String(p) + '&per_page=10';

    const userResponse = await pyroNet.request({
      url: fullUrl,
      method: 'GET',
      headers: DEFAULT_HEADERS
    });

    const status = userResponse ? (userResponse.status != null ? userResponse.status : userResponse.statusCode) : 0;
    if (status !== 200) return [];

    const userData = parseJsonBody(userResponse);
    const users = userData ? userData.data : null;
    if (!Array.isArray(users) || users.length === 0) return [];

    const targetUser = users[0] || {};
    const profileUrl = targetUser.artstation_profile_url != null ? targetUser.artstation_profile_url : '';
    const projects = targetUser.sample_projects;
    if (!Array.isArray(projects) || projects.length === 0) return [];

    const results = [];
    for (let i = 0; i < projects.length; i++) {
      const project = projects[i] || {};
      if (project.smaller_square_cover_url != null) {
        const projectUrl = project.url != null ? String(project.url) : '';
        let hashId = '';
        if (projectUrl.indexOf('/artwork/') !== -1) {
          const parts = projectUrl.split('/artwork/');
          if (parts.length > 1) hashId = parts[1];
        } else if (projectUrl.length > 5) {
          const parts = projectUrl.split('/');
          hashId = parts[parts.length - 1];
        }

        if (hashId === '') continue;

        const rawUrl = project.smaller_square_cover_url;
        const largeUrl = toLargeImageUrl(rawUrl);
        const title = project.title != null ? project.title : 'Untitled';

        results.push({
          id: hashId,
          url: largeUrl,
          thumbnail: rawUrl,
          title: title,
          originUrl: project.permalink != null ? project.permalink : projectUrl,
          author: targetUser.full_name != null ? targetUser.full_name : 'Unknown',
          authorAvatar: targetUser.large_avatar_url != null ? targetUser.large_avatar_url : '',
          authorUrl: profileUrl,
          httpHeaders: {
            'Referer': 'https://www.artstation.com/',
            'User-Agent': DEFAULT_USER_AGENT
          },
          tags: [title || 'ArtStation']
        });
      }
    }
    return results;
  }
}

async function getDetail(id, options) {
  const wallpaperId = id != null ? String(id) : '';
  const url = BASE_URL + '/projects/' + encodeURIComponent(wallpaperId) + '.json';
  const response = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: DEFAULT_HEADERS
  });

  const status = response ? (response.status != null ? response.status : response.statusCode) : 0;
  if (status !== 200) {
    return null;
  }

  const data = parseJsonBody(response) || {};
  const assets = Array.isArray(data.assets) ? data.assets : [];
  const images = [];
  for (let i = 0; i < assets.length; i++) {
    const asset = assets[i] || {};
    if (asset.image_url != null) {
      images.push(asset.image_url);
    }
  }

  const softwareItems = [];
  const rawSoftware = Array.isArray(data.software_items) ? data.software_items : [];
  for (let i = 0; i < rawSoftware.length; i++) {
    softwareItems.push({
      name: rawSoftware[i].name,
      icon_url: rawSoftware[i].icon_url
    });
  }

  const userObj = data.user || {};
  return {
    id: wallpaperId,
    title: data.title != null ? data.title : '',
    images: images,
    highResUrl: images.length > 0 ? images[0] : '',
    originUrl: data.permalink,
    author: userObj.full_name != null ? userObj.full_name : '',
    authorAvatar: userObj.medium_avatar_url,
    authorUrl: userObj.permalink,
    description: data.description != null ? data.description : '',
    tags: Array.isArray(data.tags) ? data.tags : [],
    views_count: data.views_count != null ? data.views_count : 0,
    likes_count: data.likes_count != null ? data.likes_count : 0,
    software_items: softwareItems,
    published_at: data.published_at
  };
}

globalThis.manifest = manifest;
globalThis.init = init;
globalThis.getConfigSchema = getConfigSchema;
globalThis.search = search;
globalThis.getDetail = getDetail;
