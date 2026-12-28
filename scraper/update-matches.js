import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const OUTPUT_PATH = path.resolve(__dirname, '..', 'public', 'matches.json');
const FETCH_TIMEOUT_MS = 12000;
const USER_AGENT =
  'Mozilla/5.0 (compatible; NabdSportBot/1.2; +https://github.com/atherz1980-dotcom/sports-news-app)';

const ESPN_LEAGUES = [
  { code: 'ksa.1', name: 'دوري روشن السعودي' },
  { code: 'eng.1', name: 'الدوري الإنجليزي الممتاز' },
  { code: 'esp.1', name: 'الدوري الإسباني' },
  { code: 'ita.1', name: 'الدوري الإيطالي' },
  { code: 'ger.1', name: 'الدوري الألماني' },
  { code: 'fra.1', name: 'الدوري الفرنسي' },
  { code: 'uefa.champions', name: 'دوري أبطال أوروبا' },
  { code: 'uefa.europa', name: 'الدوري الأوروبي' },
];

const THESPORTSDB_KEY = process.env.THESPORTSDB_KEY || '123';
const API_FOOTBALL_KEY = process.env.API_FOOTBALL_KEY || '';

function toIsoDate(date) {
  return date.toISOString().slice(0, 10);
}

function normalizeScore(raw) {
  if (raw === null || raw === undefined || raw === '') return null;
  const num = Number.parseInt(String(raw), 10);
  return Number.isFinite(num) ? num : null;
}

function mapEspnState(state) {
  const value = String(state ?? '').toLowerCase();
  if (value === 'in') return 'live';
  if (value === 'post') return 'finished';
  return 'upcoming';
}

function mapTsdbStatus(rawStatus, homeScore, awayScore) {
  const s = String(rawStatus ?? '').toLowerCase();
  if (
    s.includes('match finished') ||
    s === 'ft' ||
    s === 'aet' ||
    s === 'pen' ||
    s.includes('finished')
  ) {
    return 'finished';
  }
  if (
    s.includes('live') ||
    s.includes('half') ||
    s.includes('in play') ||
    /^\d+'/.test(s)
  ) {
    return 'live';
  }
  if (homeScore !== null && awayScore !== null && !s.includes('not started')) {
    return 'finished';
  }
  return 'upcoming';
}

function mapApiFootballStatus(shortCode) {
  const s = String(shortCode ?? '').toUpperCase();
  if (['FT', 'AET', 'PEN'].includes(s)) return 'finished';
  if (['1H', 'HT', '2H', 'ET', 'BT', 'P', 'LIVE'].includes(s)) return 'live';
  return 'upcoming';
}

async function fetchJson(url, headers = {}) {
  const response = await fetch(url, {
    headers: {
      'User-Agent': USER_AGENT,
      Accept: 'application/json',
      ...headers,
    },
    signal: AbortSignal.timeout(FETCH_TIMEOUT_MS),
  });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status} ${response.statusText}`);
  }
  return response.json();
}

async function fetchFromApiFootball() {
  if (!API_FOOTBALL_KEY) return [];
  const today = toIsoDate(new Date());
  const url = `https://v3.football.api-sports.io/fixtures?date=${today}`;
  const data = await fetchJson(url, { 'x-apisports-key': API_FOOTBALL_KEY });
  const fixtures = Array.isArray(data?.response) ? data.response : [];

  return fixtures.slice(0, 60).map((item) => {
    const fixture = item.fixture ?? {};
    const league = item.league ?? {};
    const teams = item.teams ?? {};
    const goals = item.goals ?? {};
    const status = mapApiFootballStatus(fixture.status?.short);
    const kickoffIso = fixture.date
      ? new Date(fixture.date).toISOString()
      : new Date().toISOString();

    return {
      id: `apifb-${fixture.id}`,
      league: league.name || 'كرة قدم',
      homeTeam: teams.home?.name || 'فريق 1',
      awayTeam: teams.away?.name || 'فريق 2',
      homeScore: status === 'upcoming' ? null : normalizeScore(goals.home),
      awayScore: status === 'upcoming' ? null : normalizeScore(goals.away),
      homeLogo: teams.home?.logo || '',
      awayLogo: teams.away?.logo || '',
      status,
      kickoffTime: kickoffIso,
      date: kickoffIso.slice(0, 10),
    };
  });
}

async function fetchEspnLeague(leagueConfig) {
  try {
    const url = `https://site.api.espn.com/apis/site/v2/sports/soccer/${leagueConfig.code}/scoreboard`;
    const data = await fetchJson(url);
    const events = Array.isArray(data?.events) ? data.events : [];
    const results = [];

    for (const event of events) {
      const competition = event?.competitions?.[0];
      const competitors = Array.isArray(competition?.competitors)
        ? competition.competitors
        : [];
      const home = competitors.find((c) => c.homeAway === 'home');
      const away = competitors.find((c) => c.homeAway === 'away');
      if (!home || !away) continue;

      const status = mapEspnState(event?.status?.type?.state);
      const kickoffDate = event?.date ? new Date(event.date) : new Date();
      if (Number.isNaN(kickoffDate.getTime())) continue;
      const kickoffIso = kickoffDate.toISOString();

      results.push({
        id: `espn-${leagueConfig.code}-${event.id}`,
        league: leagueConfig.name,
        homeTeam: home.team?.displayName || home.team?.name || 'فريق 1',
        awayTeam: away.team?.displayName || away.team?.name || 'فريق 2',
        homeScore: status === 'upcoming' ? null : normalizeScore(home.score),
        awayScore: status === 'upcoming' ? null : normalizeScore(away.score),
        homeLogo: home.team?.logo || '',
        awayLogo: away.team?.logo || '',
        status,
        kickoffTime: kickoffIso,
        date: kickoffIso.slice(0, 10),
      });
    }

    console.log(`[OK] ESPN ${leagueConfig.name}: ${results.length} matches`);
    return results;
  } catch (error) {
    console.warn(`[WARN] ESPN ${leagueConfig.name}: ${error.message}`);
    return [];
  }
}

async function fetchFromTheSportsDb() {
  try {
    const today = toIsoDate(new Date());
    const url = `https://www.thesportsdb.com/api/v1/json/${THESPORTSDB_KEY}/eventsday.php?d=${today}&s=Soccer`;
    const data = await fetchJson(url);
    const events = Array.isArray(data?.events) ? data.events : [];

    const results = events.slice(0, 30).map((event) => {
      const homeScore = normalizeScore(event.intHomeScore);
      const awayScore = normalizeScore(event.intAwayScore);
      const rawTime = event.strTime || '00:00:00';
      const dateStr = event.dateEvent || today;
      const parsed = new Date(`${dateStr}T${rawTime.replace(/Z$/, '')}Z`);
      const kickoffIso = Number.isNaN(parsed.getTime())
        ? `${dateStr}T00:00:00.000Z`
        : parsed.toISOString();
      const status = mapTsdbStatus(event.strStatus, homeScore, awayScore);

      return {
        id: `tsdb-${event.idEvent}`,
        league: event.strLeague || 'مباريات اليوم',
        homeTeam: event.strHomeTeam || 'فريق 1',
        awayTeam: event.strAwayTeam || 'فريق 2',
        homeScore: status === 'upcoming' ? null : homeScore,
        awayScore: status === 'upcoming' ? null : awayScore,
        homeLogo: event.strHomeTeamBadge || '',
        awayLogo: event.strAwayTeamBadge || '',
        status,
        kickoffTime: kickoffIso,
        date: dateStr,
      };
    });

    console.log(`[OK] TheSportsDB fallback: ${results.length} matches`);
    return results;
  } catch (error) {
    console.warn(`[WARN] TheSportsDB: ${error.message}`);
    return [];
  }
}

function deduplicateAndSort(matches) {
  const seen = new Set();
  const unique = [];
  const nowMs = Date.now();
  const maxPastMs = 1000 * 60 * 60 * 24 * 10;
  const maxFutureMs = 1000 * 60 * 60 * 24 * 10;

  for (const match of matches) {
    const kickoffMs = new Date(match.kickoffTime).getTime();
    if (
      match.status !== 'live' &&
      (nowMs - kickoffMs > maxPastMs || kickoffMs - nowMs > maxFutureMs)
    ) {
      continue;
    }
    const key = `${match.date}|${match.homeTeam.toLowerCase()}|${match.awayTeam.toLowerCase()}`;
    if (seen.has(key)) continue;
    seen.add(key);
    unique.push(match);
  }

  const statusRank = { live: 0, upcoming: 1, finished: 2 };
  return unique.sort((a, b) => {
    const rankDiff = (statusRank[a.status] ?? 3) - (statusRank[b.status] ?? 3);
    if (rankDiff !== 0) return rankDiff;
    if (a.status === 'finished') {
      return new Date(b.kickoffTime).getTime() - new Date(a.kickoffTime).getTime();
    }
    return new Date(a.kickoffTime).getTime() - new Date(b.kickoffTime).getTime();
  });
}

async function main() {
  let collected = [];

  if (API_FOOTBALL_KEY) {
    try {
      collected = await fetchFromApiFootball();
      console.log(`[OK] API-Football: ${collected.length} matches`);
    } catch (error) {
      console.warn(`[WARN] API-Football failed, falling back: ${error.message}`);
    }
  }

  if (collected.length === 0) {
    const espnBuckets = await Promise.all(
      ESPN_LEAGUES.map((league) => fetchEspnLeague(league)),
    );
    collected = espnBuckets.flat();
  }

  const tsdbMatches = await fetchFromTheSportsDb();
  const merged = deduplicateAndSort([...collected, ...tsdbMatches]);

  if (merged.length === 0) {
    console.warn('[WARN] No matches returned from any API. Writing empty safe array if missing.');
    try {
      await fs.access(OUTPUT_PATH);
      return;
    } catch {
      await fs.mkdir(path.dirname(OUTPUT_PATH), { recursive: true });
      await fs.writeFile(OUTPUT_PATH, '[]\n', 'utf8');
      return;
    }
  }

  await fs.mkdir(path.dirname(OUTPUT_PATH), { recursive: true });
  await fs.writeFile(OUTPUT_PATH, `${JSON.stringify(merged, null, 2)}\n`, 'utf8');
  console.log(`[DONE] Saved ${merged.length} matches to ${OUTPUT_PATH}`);
}

main().catch((error) => {
  console.error('[FATAL]', error);
  process.exitCode = 1;
});
