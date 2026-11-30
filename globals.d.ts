declare global {
  var require: (id: string) => any;
  var module: { exports: any };
  var mediaWebsites: string[] | undefined;
  var songWebsites: string[] | undefined;
  var gameWebsites: string[] | undefined;
}

export {};
