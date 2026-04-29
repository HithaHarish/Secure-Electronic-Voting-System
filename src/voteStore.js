export function saveVote(data) {
  localStorage.setItem("latest_vote", JSON.stringify(data));
}

export function getVote() {
  const item = localStorage.getItem("latest_vote");
  return item ? JSON.parse(item) : null;
}

export function clearVote() {
  localStorage.removeItem("latest_vote");
}
